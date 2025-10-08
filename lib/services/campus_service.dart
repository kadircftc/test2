import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/campus.dart';
import 'api_service.dart';
import 'auth_service.dart';

class CampusService {
  static Future<List<Campus>> getCampuses() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/campuses');
    final response = await http.get(url, headers: headers);

    print('GetCampuses Response Status: ${response.statusCode}');
    print('GetCampuses Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List campusesJson = data['\$values'] ?? [];
        return campusesJson.map((json) => Campus.fromJson(json)).toList();
      } catch (e) {
        print('Error parsing campuses: $e');
        throw Exception('Kampüs listesi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception(
          'Kampüs listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<Campus> addCampus({
    required String name,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/campuses');
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'name': name,
      }),
    );

    print('AddCampus Response Status: ${response.statusCode}');
    print('AddCampus Response Body: ${response.body}');

    if (response.statusCode == 201) {
      try {
        final campus = Campus.fromJson(jsonDecode(response.body));
        if (campus.id == 0 || campus.name.isEmpty) {
          throw Exception('Sunucu geçersiz yerleşke verisi döndürdü');
        }
        return campus;
      } catch (e) {
        print('Error parsing added campus: $e');
        throw Exception('Eklenen yerleşke verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception('Yerleşke eklenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<Campus> updateCampus({
    required int id,
    required String name,
    String? address,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/campuses/$id');
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'id': id,
        'name': name,
        if (address != null && address.isNotEmpty) 'address': address,
      }),
    );

    print('UpdateCampus Response Status: ${response.statusCode}');
    print('UpdateCampus Response Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      if (response.statusCode == 204) {
        return Campus(
          id: id,
          name: name,
          address: address,
        );
      }

      try {
        final campus = Campus.fromJson(jsonDecode(response.body));
        if (campus.id == 0 || campus.name.isEmpty) {
          throw Exception('Sunucu geçersiz yerleşke verisi döndürdü');
        }
        return campus;
      } catch (e) {
        print('Error parsing updated campus: $e');
        throw Exception(
            'Güncellenen yerleşke verisi işlenirken hata oluştu: $e');
      }
    } else {
      throw Exception(
          'Yerleşke güncellenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<void> deleteCampus(int id) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/campuses/$id');
    final response = await http.delete(url, headers: headers);

    print('DeleteCampus Response Status: ${response.statusCode}');
    print('DeleteCampus Response Body: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Yerleşke silinemedi! Status: ${response.statusCode}');
    }
  }
}
