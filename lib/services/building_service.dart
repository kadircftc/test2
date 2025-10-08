import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/building.dart';
import 'api_service.dart';
import 'auth_service.dart';

class BuildingService {
  static Map<String, dynamic> _refCache = {};
  static Set<String> _processedIds = {};

  static void _cacheObject(String id, Map<String, dynamic> obj) {
    _refCache[id] = obj;
  }

  static Map<String, dynamic>? _resolveRef(Map<String, dynamic> json) {
    if (json.containsKey('\$ref')) {
      final refId = json['\$ref'];
      return _refCache[refId];
    }
    if (json.containsKey('\$id')) {
      _cacheObject(json['\$id'], json);
    }
    return json;
  }

  static List<Map<String, dynamic>> _extractBuildings(
      Map<String, dynamic> data) {
    List<Map<String, dynamic>> buildings = [];
    _refCache.clear();
    _processedIds.clear();

    // First pass: cache all objects with $id
    void cacheObjects(dynamic obj) {
      if (obj is Map<String, dynamic>) {
        if (obj.containsKey('\$id')) {
          _cacheObject(obj['\$id'], obj);
        }
        obj.values.forEach((value) {
          if (value is Map || value is List) {
            cacheObjects(value);
          }
        });
      } else if (obj is List) {
        obj.forEach((item) {
          if (item is Map || item is List) {
            cacheObjects(item);
          }
        });
      }
    }

    // Second pass: collect all buildings while avoiding circular references
    void collectBuildings(dynamic obj, [String? currentId]) {
      if (obj == null) return;

      if (obj is Map<String, dynamic>) {
        // Check if we've already processed this object
        if (obj.containsKey('\$id')) {
          final id = obj['\$id'];
          if (_processedIds.contains(id)) return;
          _processedIds.add(id);
        }

        // If it's a building, add it to the list
        if (obj.containsKey('name') && obj.containsKey('facultyId')) {
          // Create a clean copy without circular references
          final cleanBuilding = {
            'id': obj['id'],
            'name': obj['name'],
            'facultyId': obj['facultyId'],
            'createdAt': obj['createdAt'] ?? DateTime.now().toIso8601String(),
          };

          // Handle faculty reference
          if (obj['faculty'] != null &&
              obj['faculty'] is Map<String, dynamic>) {
            final facultyRef =
                _resolveRef(obj['faculty'] as Map<String, dynamic>);
            if (facultyRef != null) {
              cleanBuilding['faculty'] = {
                'id': facultyRef['id'],
                'name': facultyRef['name'],
              };
            }
          }

          // Handle floors
          if (obj['floors'] != null && obj['floors'] is Map<String, dynamic>) {
            final floorsMap = obj['floors'] as Map<String, dynamic>;
            if (floorsMap['\$values'] != null) {
              cleanBuilding['floors'] = {'\$values': floorsMap['\$values']};
            }
          }

          buildings.add(cleanBuilding);
        }

        // Process $values arrays
        if (obj.containsKey('\$values')) {
          final values = obj['\$values'] as List;
          for (var item in values) {
            if (item is Map<String, dynamic>) {
              if (item.containsKey('\$ref')) {
                final resolved = _resolveRef(item);
                if (resolved != null) {
                  collectBuildings(resolved);
                }
              } else {
                collectBuildings(item);
              }
            }
          }
        }
      } else if (obj is List) {
        for (var item in obj) {
          if (item is Map || item is List) {
            collectBuildings(item);
          }
        }
      }
    }

    cacheObjects(data);
    collectBuildings(data);
    return buildings;
  }

  static Future<List<Building>> getBuildings() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/buildings');
    final response = await http.get(url, headers: headers);

    print('GetBuildings Response Status: ${response.statusCode}');
    print('GetBuildings Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final dynamic data = jsonDecode(response.body);
        List<Map<String, dynamic>> buildingsJson;

        if (data is Map<String, dynamic>) {
          buildingsJson = _extractBuildings(data);
        } else if (data is List) {
          buildingsJson =
              data.map((item) => item as Map<String, dynamic>).toList();
        } else {
          throw Exception('Unexpected data format from server');
        }

        print('Parsed Buildings JSON: $buildingsJson');

        final buildings = buildingsJson
            .where((json) =>
                json != null &&
                json['id'] != null &&
                json['name'] != null &&
                json['name'].toString().isNotEmpty)
            .map((json) => Building.fromJson(json))
            .toList();

        print('Converted Buildings: $buildings');
        return buildings;
      } catch (e, stackTrace) {
        print('Error parsing buildings: $e');
        print('Stack trace: $stackTrace');
        throw Exception('Bina listesi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception(
          'Bina listesi alınamadı! Status: ${response.statusCode}, Body: ${response.body}');
    }
  }

  static Future<List<Building>> getBuildingsByFaculty(int facultyId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse(
        '${ApiService.baseUrl}/admin/buildings/by-faculty/$facultyId');
    final response = await http.get(url, headers: headers);

    print('GetBuildingsByFaculty Response Status: ${response.statusCode}');
    print('GetBuildingsByFaculty Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List buildingsJson = data['\$values'] ?? [];
        return buildingsJson.map((json) => Building.fromJson(json)).toList();
      } catch (e) {
        print('Error parsing buildings by faculty: $e');
        throw Exception(
            'Fakülteye ait bina listesi işlenirken hata oluştu: $e');
      }
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception(
          'Fakülteye ait bina listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<List<Building>> searchBuildings(String name) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url =
        Uri.parse('${ApiService.baseUrl}/admin/buildings/search').replace(
      queryParameters: {'name': name},
    );
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      try {
        final dynamic data = jsonDecode(response.body);
        List buildingsJson;

        if (data is Map<String, dynamic> && data['\$values'] != null) {
          buildingsJson = data['\$values'] as List;
        } else if (data is List) {
          buildingsJson = data;
        } else {
          buildingsJson = [];
        }

        // Filter out invalid buildings
        return buildingsJson
            .where((json) =>
                json != null &&
                json is Map<String, dynamic> &&
                json['id'] != null &&
                json['name'] != null &&
                json['name'].toString().isNotEmpty)
            .map((json) => Building.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('Error searching buildings: $e');
        throw Exception('Bina araması yapılırken hata oluştu: $e');
      }
    } else {
      throw Exception(
          'Bina araması yapılamadı! Status: ${response.statusCode}');
    }
  }

  static Future<Building> addBuilding(
      String name, int facultyId, int campusId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/buildings');
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(
          {'name': name, 'facultyId': facultyId, 'campusId': campusId}),
    );

    if (response.statusCode == 201) {
      try {
        final building = Building.fromJson(jsonDecode(response.body));
        if (building.id == 0 || building.name.isEmpty) {
          throw Exception('Sunucu geçersiz bina verisi döndürdü');
        }
        return building;
      } catch (e) {
        print('Error parsing added building: $e');
        throw Exception('Eklenen bina verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Bina eklenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<Building> updateBuilding(int id, String name) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // Önce mevcut binayı al
    final getUrl = Uri.parse('${ApiService.baseUrl}/admin/buildings/$id');
    final getResponse = await http.get(getUrl, headers: headers);

    print('GetBuilding Response Status: ${getResponse.statusCode}');
    print('GetBuilding Response Body: ${getResponse.body}');

    if (getResponse.statusCode != 200) {
      throw Exception(
          'Bina bilgileri alınamadı! Status: ${getResponse.statusCode}');
    }

    final existingBuilding = jsonDecode(getResponse.body);
    final facultyId = existingBuilding['facultyId'];

    if (facultyId == null) {
      throw Exception('Bina bilgileri eksik!');
    }

    final url = Uri.parse('${ApiService.baseUrl}/admin/buildings/$id');

    final requestBody = {'name': name, 'facultyId': facultyId};

    print('UpdateBuilding Request Body: $requestBody');

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    print('UpdateBuilding Response Status: ${response.statusCode}');
    print('UpdateBuilding Response Body: ${response.body}');

    // Başarılı yanıt durumlarını kontrol et (200 OK veya 204 No Content)
    if (response.statusCode == 200 || response.statusCode == 204) {
      try {
        // 204 No Content durumunda mevcut bina bilgilerini kullan
        if (response.statusCode == 204 || response.body.isEmpty) {
          return Building(
            id: id,
            name: name,
            facultyId: facultyId,
            createdAt: DateTime.now().toIso8601String(),
          );
        }

        // 200 OK durumunda yanıtı parse et
        final building = Building.fromJson(jsonDecode(response.body));
        if (building.id == 0) {
          // ID 0 ise mevcut ID'yi kullan
          return building.copyWith(id: id);
        }
        return building;
      } catch (e) {
        print('Error parsing updated building: $e');
        // Parse hatası durumunda basit bir Building objesi döndür
        return Building(
          id: id,
          name: name,
          facultyId: facultyId,
          createdAt: DateTime.now().toIso8601String(),
        );
      }
    } else {
      final errorBody = response.body;
      print('Error updating building: $errorBody');
      throw Exception(
          'Bina güncellenemedi! Status: ${response.statusCode}, Hata: $errorBody');
    }
  }

  static Future<void> deleteBuilding(int id) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/buildings/$id');
    final response = await http.delete(url, headers: headers);

    if (response.statusCode == 404) {
      throw Exception(
          'Bina bulunamadı. Muhtemelen daha önce silinmiş olabilir.');
    } else if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
          'Bina silinemedi! Status: ${response.statusCode}, Hata: ${response.body}');
    }
  }
}
