import 'dart:convert';
import 'dart:html' as html;

import 'package:http/http.dart' as http;

import '../models/log.dart';
import 'api_service.dart';
import 'auth_service.dart';

class LogService {
  // Static cache to store user information
  static final Map<int, Map<String, dynamic>> _userCache = {};

  // Getter for the user cache
  static Map<String, dynamic>? getCachedUser(int userId) {
    return _userCache[userId];
  }

  static Future<List<Log>> getLogs({
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    String? action,
    int? userId,
    String? username,
    String? keyword,
    int? page,
    int? pageSize,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    print('LogService: Token alındı: ${token != null}');

    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    print('LogService: Headers: $headers');

    final queryParams = <String, String>{};
    if (startDateUtc != null)
      queryParams['StartDateUtc'] = startDateUtc.toUtc().toIso8601String();
    if (endDateUtc != null)
      queryParams['EndDateUtc'] = endDateUtc.toUtc().toIso8601String();
    if (action != null && action != 'Tümü') queryParams['Action'] = action;
    if (userId != null) queryParams['UserId'] = userId.toString();
    if (username != null) queryParams['Username'] = username;
    if (keyword != null) queryParams['Keyword'] = keyword;
    if (page != null) queryParams['Page'] = page.toString();
    if (pageSize != null) queryParams['PageSize'] = pageSize.toString();

    print('LogService: Query Params: $queryParams');

    final url = Uri.parse('${ApiService.baseUrl}/admin/logs')
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    print('LogService: URL: $url');

    final response = await http.get(url, headers: headers);
    print('LogService: Response Status: ${response.statusCode}');
    print('LogService: Response Headers: ${response.headers}');
    print('LogService: Response Body: ${response.body}');

    if (response.statusCode == 204) {
      print('LogService: Boş liste döndürülüyor (204)');
      return [];
    }
    if (response.statusCode == 200) {
      if (response.headers['content-type']?.contains('application/json') ??
          false) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('LogService: Parsed Data Keys: ${data.keys}');

        List<dynamic> logsJson;
        if (data.containsKey('logs')) {
          if (data['logs'] is Map && data['logs'].containsKey('\$values')) {
            logsJson = data['logs']['\$values'] ?? [];
          } else {
            logsJson = data['logs'] ?? [];
          }
        } else if (data.containsKey('\$values')) {
          logsJson = data['\$values'] ?? [];
        } else {
          logsJson = data['items'] ?? [];
        }

        print('LogService: Logs JSON: $logsJson');
        print('LogService: Logs JSON Length: ${logsJson.length}');

        final result = _parseLogsWithUserCache(logsJson);
        print('LogService: Final Result Length: ${result.length}');
        return result;
      } else {
        print('LogService: API JSON döndürmüyor!');
        throw Exception('API JSON döndürmüyor: ${response.body}');
      }
    } else {
      print('LogService: API Hatası! Status: ${response.statusCode}');
      throw Exception(
          'Log listesi alınamadı! Status: ${response.statusCode}, Body: ${response.body}');
    }
  }

  static List<Log> _parseLogsWithUserCache(List<dynamic> logsJson) {
    print(
        'LogService: Parsing logs with cache. Input length: ${logsJson.length}');
    // Clear the cache before processing new logs
    _userCache.clear();

    // First pass: build cache from full user objects
    for (final logJson in logsJson) {
      if (logJson == null) continue;

      print('LogService: Processing log JSON: $logJson');

      final userId = logJson['userId'] ?? 0;
      final user = logJson['user'];

      if (user != null && user is Map<String, dynamic>) {
        if (!user.containsKey('\$ref')) {
          print(
              'LogService: Adding user to cache - UserId: $userId, User: $user');
          _userCache[userId] = user;
        } else {
          print(
              'LogService: Skipping reference user - UserId: $userId, Ref: $user');
        }
      }
    }

    print('LogService: User cache after first pass: $_userCache');

    // Second pass: create Log objects with cached user info
    final List<Log> logs = [];
    for (final logJson in logsJson) {
      if (logJson == null) continue;

      try {
        final log = Log.fromJson(logJson);
        print(
            'LogService: Created log - ID: ${log.id}, User: ${log.userName}, Action: ${log.action}');
        logs.add(log);
      } catch (e, stackTrace) {
        print('LogService: Error creating log from JSON: $e');
        print('LogService: Stack trace: $stackTrace');
        print('LogService: Problematic JSON: $logJson');
      }
    }

    print('LogService: Final logs list size: ${logs.length}');
    return logs;
  }

  static Future<void> downloadLogsExcel({
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    String? action,
    int? userId,
    String? username,
    String? keyword,
    int? page,
    int? pageSize,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final queryParams = <String, String>{};
    if (startDateUtc != null)
      queryParams['StartDateUtc'] = startDateUtc.toUtc().toIso8601String();
    if (endDateUtc != null)
      queryParams['EndDateUtc'] = endDateUtc.toUtc().toIso8601String();
    if (action != null && action != 'Tümü') queryParams['Action'] = action;
    if (userId != null) queryParams['UserId'] = userId.toString();
    if (username != null) queryParams['Username'] = username;
    if (keyword != null) queryParams['Keyword'] = keyword;
    if (page != null) queryParams['Page'] = page.toString();
    if (pageSize != null) queryParams['PageSize'] = pageSize.toString();

    final url = Uri.parse('${ApiService.baseUrl}/admin/logs/export')
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final contentDisposition = response.headers['content-disposition'];
      String filename = 'logs.xlsx';
      if (contentDisposition != null) {
        final regex = RegExp(r'filename=([^;]+)');
        final match = regex.firstMatch(contentDisposition);
        if (match != null) {
          filename = match
              .group(1)!
              .replaceAll('"', '')
              .replaceAll('UTF-8', '')
              .trim();
        }
      }
      final blob = html.Blob([response.bodyBytes]);
      final url2 = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url2)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url2);
    } else {
      throw Exception(
          'Excel dosyası indirilemedi! Status: ${response.statusCode}, Body: ${response.body}');
    }
  }
}
