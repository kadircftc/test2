import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';
import 'base_url.dart';

class ApiService {
  static final AuthService _authService = AuthService();

  // BaseUrl - çalışma anında hesaplanan origin + /api
  static String get baseUrl => BaseUrl.baseUrl;

  // Dio instance'ını al
  static Dio get dio => _authService.dio;

  // GET request
  static Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await dio.get(path, queryParameters: queryParameters);
      return response;
    } catch (e) {
      print('GET Request Error: $e');
      rethrow;
    }
  }

  // POST request
  static Future<Response> post(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      final response =
          await dio.post(path, data: data, queryParameters: queryParameters);
      return response;
    } catch (e) {
      print('POST Request Error: $e');
      rethrow;
    }
  }

  // PUT request
  static Future<Response> put(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      final response =
          await dio.put(path, data: data, queryParameters: queryParameters);
      return response;
    } catch (e) {
      print('PUT Request Error: $e');
      rethrow;
    }
  }

  // DELETE request
  static Future<Response> delete(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await dio.delete(path, queryParameters: queryParameters);
      return response;
    } catch (e) {
      print('DELETE Request Error: $e');
      rethrow;
    }
  }

  // PATCH request
  static Future<Response> patch(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      final response =
          await dio.patch(path, data: data, queryParameters: queryParameters);
      return response;
    } catch (e) {
      print('PATCH Request Error: $e');
      rethrow;
    }
  }

  // Upload file
  static Future<Response> uploadFile(String path, String filePath,
      {Map<String, dynamic>? data}) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        if (data != null) ...data,
      });

      final response = await dio.post(path, data: formData);
      return response;
    } catch (e) {
      print('Upload File Error: $e');
      rethrow;
    }
  }

  // Download file
  static Future<Response> downloadFile(String path, String savePath,
      {void Function(int, int)? onReceiveProgress}) async {
    try {
      final response = await dio.download(
        path,
        savePath,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } catch (e) {
      print('Download File Error: $e');
      rethrow;
    }
  }
}
