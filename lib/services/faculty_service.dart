import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/faculty.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'building_service.dart';

class FacultyService {
  static Future<List<Faculty>> getFaculties() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // First try the direct faculty endpoints
    try {
      // Try primary endpoint
      final url = Uri.parse('${ApiService.baseUrl}/admin/faculties');
      final response = await http.get(url, headers: headers);

      print('GetFaculties Response Status: ${response.statusCode}');
      print('GetFaculties Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List facultiesJson = data['\$values'] ?? [];
        final Map<int, Faculty> uniqueFaculties = {};

        for (var json in facultiesJson) {
          if (json is Map<String, dynamic>) {
            final faculty = Faculty.fromJson(json);
            if (faculty.id != 0) {
              // Skip invalid faculties
              uniqueFaculties[faculty.id] = faculty;
            }
          }
        }
        return uniqueFaculties.values.toList();
      }

      // Try alternative endpoint
      final alternativeUrl =
          Uri.parse('${ApiService.baseUrl}/admin/buildings/faculties');
      final alternativeResponse =
          await http.get(alternativeUrl, headers: headers);

      if (alternativeResponse.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(alternativeResponse.body);
        final List facultiesJson = data['\$values'] ?? [];
        final Map<int, Faculty> uniqueFaculties = {};

        for (var json in facultiesJson) {
          if (json is Map<String, dynamic>) {
            final faculty = Faculty.fromJson(json);
            if (faculty.id != 0) {
              // Skip invalid faculties
              uniqueFaculties[faculty.id] = faculty;
            }
          }
        }
        return uniqueFaculties.values.toList();
      }
    } catch (e) {
      print('Error accessing faculty endpoints: $e');
    }

    // If both direct endpoints fail, extract faculties from buildings
    print(
        'Direct faculty endpoints failed. Extracting faculties from buildings...');
    try {
      final buildings = await BuildingService.getBuildings();
      final Map<int, Faculty> uniqueFaculties = {};

      for (var building in buildings) {
        if (building.faculty != null &&
            building.faculty!['id'] != null &&
            building.faculty!['name'] != null) {
          final facultyId = building.faculty!['id'] as int;
          if (facultyId != 0) {
            // Skip invalid faculties
            uniqueFaculties[facultyId] = Faculty(
              id: facultyId,
              name: building.faculty!['name'] as String,
              campusId: (building.faculty!['campusId'] as int?) ?? 0,
            );
          }
        }
      }

      final result = uniqueFaculties.values.toList();
      print('Extracted faculties from buildings: $result');
      return result;
    } catch (e) {
      print('Error extracting faculties from buildings: $e');
      throw Exception('Fakülte listesi alınamadı: $e');
    }
  }

  static Future<List<Faculty>> getFacultiesByCampus(int campusId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url =
        Uri.parse('${ApiService.baseUrl}/admin/faculties/by-campus/$campusId');
    final response = await http.get(url, headers: headers);

    print('GetFaculties Response Status: ${response.statusCode}');
    print('GetFaculties Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List facultiesJson = data['\$values'] ?? [];
        final Map<String, dynamic> references = {};
        final Set<String> processedRefs = {};

        // İlk geçiş: Tüm referansları topla
        void collectReferences(dynamic item) {
          if (item is Map<String, dynamic>) {
            final String? id = item['\$id']?.toString();
            if (id != null) {
              references[id] = Map<String, dynamic>.from(item);
            }

            item.forEach((key, value) {
              if (value is Map<String, dynamic>) {
                collectReferences(value);
              } else if (value is List) {
                for (var element in value) {
                  if (element is Map<String, dynamic>) {
                    collectReferences(element);
                  }
                }
              }
            });
          }
        }

        // Referansları çözümle
        dynamic resolveReference(dynamic item) {
          if (item is Map<String, dynamic>) {
            if (item['\$ref'] != null) {
              final String ref = item['\$ref'].toString();
              if (processedRefs.contains(ref)) {
                return references[ref];
              }
              processedRefs.add(ref);
              final resolved = references[ref];
              if (resolved != null) {
                final result = Map<String, dynamic>.from(resolved);
                result.forEach((key, value) {
                  result[key] = resolveReference(value);
                });
                return result;
              }
            } else {
              final result = Map<String, dynamic>.from(item);
              result.forEach((key, value) {
                result[key] = resolveReference(value);
              });
              return result;
            }
          } else if (item is List) {
            return item.map((e) => resolveReference(e)).toList();
          }
          return item;
        }

        // Tüm veriyi tara ve referansları topla
        collectReferences(data);

        // Fakülteleri işle
        List<Faculty> faculties = [];
        for (var item in facultiesJson) {
          if (item is Map<String, dynamic>) {
            processedRefs
                .clear(); // Her fakülte için referans işleme geçmişini temizle
            final resolvedItem = resolveReference(item);
            if (resolvedItem != null) {
              final faculty = Faculty.fromJson(resolvedItem);
              faculties.add(faculty);
            }
          }
        }

        return faculties;
      } catch (e, stackTrace) {
        print('Error parsing faculties: $e');
        print('Stack trace: $stackTrace');
        throw Exception('Fakülte listesi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception(
          'Fakülte listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<Faculty> addFaculty({
    required String name,
    required int campusId,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/faculties');
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'name': name,
        'campusId': campusId,
      }),
    );

    print('AddFaculty Response Status: ${response.statusCode}');
    print('AddFaculty Response Body: ${response.body}');

    if (response.statusCode == 201) {
      try {
        final faculty = Faculty.fromJson(jsonDecode(response.body));
        if (faculty.id == 0 || faculty.name.isEmpty) {
          throw Exception('Sunucu geçersiz fakülte verisi döndürdü');
        }
        return faculty;
      } catch (e) {
        print('Error parsing added faculty: $e');
        throw Exception('Eklenen fakülte verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Fakülte eklenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<Faculty> updateFaculty({
    required int id,
    required String name,
    required int campusId,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/faculties/$id');
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'id': id,
        'name': name,
        'campusId': campusId,
      }),
    );

    print('UpdateFaculty Response Status: ${response.statusCode}');
    print('UpdateFaculty Response Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      if (response.statusCode == 204) {
        return Faculty(
          id: id,
          name: name,
          campusId: campusId,
        );
      }

      try {
        final faculty = Faculty.fromJson(jsonDecode(response.body));
        if (faculty.id == 0 || faculty.name.isEmpty) {
          throw Exception('Sunucu geçersiz fakülte verisi döndürdü');
        }
        return faculty;
      } catch (e) {
        print('Error parsing updated faculty: $e');
        throw Exception(
            'Güncellenen fakülte verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Fakülte güncellenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<void> deleteFaculty(int id) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/faculties/$id');
    final response = await http.delete(url, headers: headers);

    print('DeleteFaculty Response Status: ${response.statusCode}');
    print('DeleteFaculty Response Body: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Fakülte silinemedi! Status: ${response.statusCode}');
    }
  }
}
