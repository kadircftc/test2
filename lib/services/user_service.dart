import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'api_service.dart';
import 'auth_service.dart';

class UserService {
  static Future<List<User>> getUsers() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/users');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List usersJson = data['\$values'] ?? [];
      return usersJson.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception(
          'Kullanıcı listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<List<User>> getSecurityPersonnel() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url =
        Uri.parse('${ApiService.baseUrl}/admin/users/security-personnel');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List usersJson = data['\$values'] ?? [];
      return usersJson.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception(
          'Güvenlik personeli listesi alınamadı! Status: ${response.statusCode}');
    }
  }

  static Future<User> addUser(Map<String, dynamic> userData) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/users');
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(userData),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Kullanıcı eklenemedi! Status: ${response.statusCode}');
    }
  }

  static Future<User> updateUser(
      int userId, Map<String, dynamic> userData) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // Önce mevcut kullanıcıyı al
    final getUrl = Uri.parse('${ApiService.baseUrl}/admin/users/$userId');
    final getResponse = await http.get(getUrl, headers: headers);

    print('GetUser Response Status: ${getResponse.statusCode}');
    print('GetUser Response Body: ${getResponse.body}');

    if (getResponse.statusCode != 200) {
      throw Exception(
          'Kullanıcı bilgileri alınamadı! Status: ${getResponse.statusCode}');
    }

    final existingUser = jsonDecode(getResponse.body);

    final requestBody = {
      'id': userId,
      'firstName': userData['firstName'] ?? existingUser['firstName'],
      'lastName': userData['lastName'] ?? existingUser['lastName'],
      'username': userData['username'] ?? existingUser['username'],
      'isStudent': userData['isStudent'] ?? existingUser['isStudent'],
      'role': userData['role'] ?? existingUser['role'],
    };

    print('UpdateUser Request Body: $requestBody');

    final url = Uri.parse('${ApiService.baseUrl}/admin/users/$userId');
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    print('UpdateUser Response Status: ${response.statusCode}');
    print('UpdateUser Response Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      try {
        // 204 No Content durumunda mevcut kullanıcı bilgilerini kullan
        if (response.statusCode == 204 || response.body.isEmpty) {
          return User.fromJson(requestBody);
        }

        final user = User.fromJson(jsonDecode(response.body));
        return user;
      } catch (e) {
        print('Error parsing updated user: $e');
        // Parse hatası durumunda request body'den User objesi oluştur
        return User.fromJson(requestBody);
      }
    } else {
      final errorBody = response.body;
      print('Error updating user: $errorBody');
      throw Exception(
          'Kullanıcı güncellenemedi! Status: ${response.statusCode}, Hata: $errorBody');
    }
  }

  static Future<void> deleteUser(int userId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final url = Uri.parse('${ApiService.baseUrl}/admin/users/$userId');
    final response = await http.delete(url, headers: headers);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Kullanıcı silinemedi! Status: ${response.statusCode}');
    }
  }
}
