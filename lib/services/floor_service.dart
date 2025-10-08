import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/floor.dart';
import 'api_service.dart';
import 'auth_service.dart';

class FloorService {
  static Future<List<Floor>> getFloors() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/floors');
    final response = await http.get(url, headers: headers);

    print('GetFloors Response Status: ${response.statusCode}');
    print('GetFloors Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List floorsJson = data['\$values'] ?? [];
        return floorsJson.map((json) => Floor.fromJson(json)).toList();
      } catch (e, stackTrace) {
        print('Error parsing floors: $e');
        print('Stack trace: $stackTrace');
        throw Exception('Kat listesi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Kat listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<List<Floor>> getFloorsByBuilding(int buildingId) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      // Önce bina bilgilerini alalım
      final buildingUrl =
          Uri.parse('${ApiService.baseUrl}/admin/buildings/$buildingId');
      final buildingResponse = await http.get(buildingUrl, headers: headers);

      Map<String, dynamic>? buildingData;
      if (buildingResponse.statusCode == 200) {
        buildingData = jsonDecode(buildingResponse.body);
      }

      final url = Uri.parse(
          '${ApiService.baseUrl}/admin/floors/by-building/$buildingId');
      print('Fetching floors from: $url');

      final response = await http.get(url, headers: headers);
      print('GetFloorsByBuilding Response Status: ${response.statusCode}');
      print('GetFloorsByBuilding Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> floorsJson = data['\$values'] ?? [];

        // Her kata bina bilgisini ekleyelim
        final floors = floorsJson.map((json) {
          if (buildingData != null) {
            json['building'] = buildingData;
          }
          return Floor.fromJson(json);
        }).toList();

        print('Successfully parsed ${floors.length} floors');
        return floors;
      } else {
        throw Exception(
            'Kat listesi alınamadı! Status: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Error in getFloorsByBuilding: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Kat listesi yüklenirken hata oluştu: $e');
    }
  }

  static Future<Floor> addFloor(int level, int buildingId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/floors');
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'level': level,
        'buildingId': buildingId,
      }),
    );

    print('AddFloor Response Status: ${response.statusCode}');
    print('AddFloor Response Body: ${response.body}');

    if (response.statusCode == 201) {
      try {
        final floor = Floor.fromJson(jsonDecode(response.body));
        return floor;
      } catch (e, stackTrace) {
        print('Error parsing added floor: $e');
        print('Stack trace: $stackTrace');
        throw Exception('Eklenen kat verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Kat eklenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<Floor> updateFloor(int id, int level, int buildingId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // Önce mevcut katı al
    final getUrl = Uri.parse('${ApiService.baseUrl}/admin/floors/$id');
    final getResponse = await http.get(getUrl, headers: headers);

    print('GetFloor Response Status: ${getResponse.statusCode}');
    print('GetFloor Response Body: ${getResponse.body}');

    if (getResponse.statusCode != 200) {
      throw Exception(
          'Kat bilgileri alınamadı! Status: ${getResponse.statusCode}');
    }

    final existingFloor = jsonDecode(getResponse.body);
    final currentLevel = existingFloor['level'] ?? level;
    final currentBuildingId = existingFloor['buildingId'] ?? buildingId;

    final url = Uri.parse('${ApiService.baseUrl}/admin/floors/$id');

    final requestBody = {
      'level': level == 0 ? currentLevel : level,
      'buildingId': buildingId == 0 ? currentBuildingId : buildingId,
    };

    print('UpdateFloor Request Body: $requestBody');

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    print('UpdateFloor Response Status: ${response.statusCode}');
    print('UpdateFloor Response Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      try {
        // 204 No Content durumunda mevcut kat bilgilerini kullan
        if (response.statusCode == 204 || response.body.isEmpty) {
          return Floor(
            id: id,
            name: 'Kat ${level == 0 ? currentLevel : level}',
            level: level == 0 ? currentLevel : level,
            buildingId: buildingId == 0 ? currentBuildingId : buildingId,
          );
        }

        final floor = Floor.fromJson(jsonDecode(response.body));
        return floor;
      } catch (e, stackTrace) {
        print('Error parsing updated floor: $e');
        print('Stack trace: $stackTrace');
        // Parse hatası durumunda mevcut bilgilerle yeni bir Floor objesi döndür
        return Floor(
          id: id,
          name: 'Kat ${level == 0 ? currentLevel : level}',
          level: level == 0 ? currentLevel : level,
          buildingId: buildingId == 0 ? currentBuildingId : buildingId,
        );
      }
    } else {
      final errorBody = response.body;
      print('Error updating floor: $errorBody');
      throw Exception(
          'Kat güncellenemedi! Status: ${response.statusCode}, Hata: $errorBody');
    }
  }

  static Future<void> deleteFloor(int id) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/floors/$id');
    final response = await http.delete(url, headers: headers);

    print('DeleteFloor Response Status: ${response.statusCode}');

    if (response.statusCode == 404) {
      throw Exception(
          'Kat bulunamadı. Muhtemelen daha önce silinmiş olabilir.');
    } else if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Kat silinemedi! Status: ${response.statusCode}');
    }
  }
}
