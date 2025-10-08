import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/control_point_models.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ControlPointService {
  static Future<List<ControlPointCampus>> getCampuses() async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse('${ApiService.baseUrl}/campuses');
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final campusList =
            List<Map<String, dynamic>>.from(data['\$values'] ?? []);
        return campusList
            .map((json) => ControlPointCampus.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Yerleşke listesi alınamadı! Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Yerleşke listesi yüklenirken hata oluştu: $e');
    }
  }

  static Future<List<ControlPointFaculty>> getFacultiesByCampus(
      int campusId) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url =
          Uri.parse('${ApiService.baseUrl}/faculties/by-campus/$campusId');
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final facultyList =
            List<Map<String, dynamic>>.from(data['\$values'] ?? []);
        return facultyList
            .map((json) => ControlPointFaculty.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Fakülte listesi alınamadı! Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fakülte listesi yüklenirken hata oluştu: $e');
    }
  }

  static Future<List<ControlPointBuilding>> getBuildingsByFaculty(
      int facultyId) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse(
          '${ApiService.baseUrl}/admin/buildings/by-faculty/$facultyId');
      print('Fetching buildings from: $url');

      final response = await http.get(url, headers: headers);
      print('GetBuildingsByFaculty Response Status: ${response.statusCode}');
      print('GetBuildingsByFaculty Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> buildingsJson = data['\$values'] ?? [];

        final buildings = buildingsJson
            .map((json) => ControlPointBuilding.fromJson(json))
            .toList();
        print('Successfully parsed ${buildings.length} buildings');
        return buildings;
      } else {
        throw Exception(
            'Bina listesi alınamadı! Status: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Error in getBuildingsByFaculty: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Bina listesi yüklenirken hata oluştu: $e');
    }
  }

  static Future<List<ControlPointFloor>> getFloorsByBuilding(
      int buildingId) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse(
          '${ApiService.baseUrl}/admin/floors/by-building/$buildingId');
      print('Fetching floors from: $url');

      final response = await http.get(url, headers: headers);
      print('GetFloorsByBuilding Response Status: ${response.statusCode}');
      print('GetFloorsByBuilding Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> floorsJson = data['\$values'] ?? [];

        final floors =
            floorsJson.map((json) => ControlPointFloor.fromJson(json)).toList();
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

  static Future<List<ControlPoint>> getControlPointsByFloor(int floorId) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse(
          '${ApiService.baseUrl}/admin/control-points/by-floor/$floorId');
      print('Fetching control points from: $url');

      final response = await http.get(url, headers: headers);
      print('GetControlPointsByFloor Response Status: ${response.statusCode}');
      print('GetControlPointsByFloor Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> pointsJson = data['\$values'] ?? [];

        final points =
            pointsJson.map((json) => ControlPoint.fromJson(json)).toList();
        print('Successfully parsed ${points.length} control points');
        return points;
      } else {
        throw Exception(
            'Kontrol noktaları yüklenirken hata oluştu: HTTP ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Error in getControlPointsByFloor: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Kontrol noktaları yüklenirken hata oluştu: $e');
    }
  }

  static Future<void> updateControlPointUids(
      int controlPointId, String qrUid, String nfcUid) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      // Önce mevcut kontrol noktasının bilgilerini alalım
      final getUrl = Uri.parse(
          '${ApiService.baseUrl}/admin/control-points/$controlPointId');
      final getResponse = await http.get(getUrl, headers: headers);

      if (getResponse.statusCode != 200) {
        throw Exception(
            'Kontrol noktası bilgileri alınamadı! Status: ${getResponse.statusCode}');
      }

      final existingData = jsonDecode(getResponse.body);

      // Şimdi güncelleme yapalım
      final updateUrl = Uri.parse(
          '${ApiService.baseUrl}/admin/control-points/$controlPointId');
      print('Updating control point UIDs at: $updateUrl');

      final response = await http.put(
        updateUrl,
        headers: headers,
        body: jsonEncode({
          'qrUid': qrUid,
          'nfcUid': nfcUid,
          'floorId': existingData['floorId'],
          'latitude': existingData['latitude'],
          'longitude': existingData['longitude'],
          'label': existingData['label']
        }),
      );

      print('UpdateControlPointUids Response Status: ${response.statusCode}');
      print('UpdateControlPointUids Response Body: ${response.body}');

      // 200 OK veya 204 No Content başarılı durumları
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
            'Kontrol noktası UID\'leri güncellenemedi! Status: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Error in updateControlPointUids: $e');
      print('Stack trace: $stackTrace');
      throw Exception(
          'Kontrol noktası UID\'leri güncellenirken hata oluştu: $e');
    }
  }

  static Future<void> updateControlPoint(
    int controlPointId, {
    required String label,
    required String qrUid,
    required String nfcUid,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      // Önce mevcut kontrol noktasının bilgilerini alalım
      final getUrl = Uri.parse(
          '${ApiService.baseUrl}/admin/control-points/$controlPointId');
      final getResponse = await http.get(getUrl, headers: headers);

      if (getResponse.statusCode != 200) {
        throw Exception(
            'Kontrol noktası bilgileri alınamadı! Status: ${getResponse.statusCode}');
      }

      final existingData = jsonDecode(getResponse.body);

      // Şimdi güncelleme yapalım
      final updateUrl = Uri.parse(
          '${ApiService.baseUrl}/admin/control-points/$controlPointId');
      print('Updating control point at: $updateUrl');

      final response = await http.put(
        updateUrl,
        headers: headers,
        body: jsonEncode({
          'label': label,
          'qrUid': qrUid,
          'nfcUid': nfcUid,
          'latitude': latitude,
          'longitude': longitude,
          'floorId': existingData['floorId'],
        }),
      );

      print('UpdateControlPoint Response Status: ${response.statusCode}');
      print('UpdateControlPoint Response Body: ${response.body}');

      // 200 OK veya 204 No Content başarılı durumları
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
            'Kontrol noktası güncellenemedi! Status: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Error in updateControlPoint: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Kontrol noktası güncellenirken hata oluştu: $e');
    }
  }
}
