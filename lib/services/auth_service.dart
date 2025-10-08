import 'dart:convert';
import 'dart:async';
import 'dart:html' as html;

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'base_url.dart';

class AuthService {
  static final String baseUrl = BaseUrl.baseUrl;
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userInfoKey = 'user_info';
  static const String _lastActivityKey = 'last_activity';
  static const String _sessionTimeoutKey = 'session_timeout';

  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  late Dio _dio;
  bool _initialized = false;
  bool _isRefreshing = false;
  DateTime? _lastActivity;
  Timer? _sessionTimer;
  static const int _sessionTimeoutMinutes =
      30; // 30 dakika inaktiflik sonrası logout

  // Dio instance'ını başlat
  Future<void> initializeDio() async {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest', // CSRF koruması için
      },
    ));

    // Request interceptor - her istekte token ekle ve güvenlik kontrolü
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Login/refresh ve token yokken ilk istekler için session kontrolü yapma
          final isAuthPath = options.path.contains('/auth/login') ||
              options.path.contains('/auth/refresh');

          final token = await getToken();
          if (!isAuthPath && token != null) {
            // Sadece oturum açıkken süre kontrolü yap
            if (await _isSessionExpired()) {
              await _forceLogout();
              handler.reject(DioException(
                requestOptions: options,
                error: 'Session expired',
                type: DioExceptionType.unknown,
              ));
              return;
            }
            // Son aktivite zamanını güncelle
            await _updateLastActivity();
          }

          if (token != null && await _isTokenValid(token)) {
            options.headers['Authorization'] = 'Bearer $token';
            // Güvenlik header'ları ekle
            options.headers['X-Client-Version'] = '1.0.0';
            options.headers['X-Client-Type'] = 'web';
          } else {
            // Geçersiz token varsa temizle
            await _clearInvalidTokens();
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // 401 hatası alındığında token yenilemeyi dene
          final token = await getToken();
          if (error.response?.statusCode == 401 &&
              !_isRefreshing &&
              token != null) {
            _isRefreshing = true;

            try {
              final newToken = await _refreshToken();
              if (newToken != null) {
                // Yeni token ile isteği tekrar dene
                final options = error.requestOptions;
                options.headers['Authorization'] = 'Bearer $newToken';

                final response = await _dio.fetch(options);
                _isRefreshing = false;
                handler.resolve(response);
                return;
              }
            } catch (e) {
              print('Token yenileme hatası: $e');
            }

            _isRefreshing = false;
            await _forceLogout();
          } else if (token == null) {
            // Token yoksa, döngüye girmeden logout ve login ekranına yönlendir
            await _forceLogout();
          }

          handler.next(error);
        },
      ),
    );

    // Geliştirme/diagnostik: istek/yanıt logları
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestBody: true,
      requestHeader: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      logPrint: (obj) {
        // Web konsolunda okunabilir log
        // ignore: avoid_print
        print(obj);
      },
    ));

    // Session timer'ı başlat
    _startSessionTimer();
    _initialized = true;
  }

  // Session timer'ı başlat
  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      if (await _isSessionExpired()) {
        await _forceLogout();
        timer.cancel();
      }
    });
  }

  // Session süresi dolmuş mu kontrol et
  Future<bool> _isSessionExpired() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActivity = prefs.getString(_lastActivityKey);

    // İlk isteklerde veya kullanıcı giriş yapmamışsa süresi dolmuş saymayalım
    if (lastActivity == null) return false;

    try {
      final lastActivityTime = DateTime.parse(lastActivity);
      final now = DateTime.now();
      final difference = now.difference(lastActivityTime);

      return difference.inMinutes > _sessionTimeoutMinutes;
    } catch (e) {
      return true;
    }
  }

  // Son aktivite zamanını güncelle
  Future<void> _updateLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastActivityKey, DateTime.now().toIso8601String());
  }

  // Token geçerli mi kontrol et (basit JWT decode)
  Future<bool> _isTokenValid(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp);

      final exp = payloadMap['exp'];
      if (exp == null) return false;

      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isBefore(expiry);
    } catch (e) {
      return false;
    }
  }

  // Geçersiz token'ları temizle
  Future<void> _clearInvalidTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userInfoKey);
    await prefs.remove(_lastActivityKey);
  }

  // Zorla logout
  Future<void> _forceLogout() async {
    _sessionTimer?.cancel();
    await logout();

    // Sayfayı yenile veya login sayfasına yönlendir
    if (html.window.location.pathname != '/') {
      html.window.location.href = '/';
    }
  }

  // Dio instance'ını al
  Dio get dio {
    return _dio;
  }

  // Refresh token fonksiyonu
  Future<String?> _refreshToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return null;

      final response = await Dio().post(
        '$baseUrl/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {
            'Authorization': 'Bearer $refreshToken',
            'X-Client-Version': '1.0.0',
            'X-Client-Type': 'web',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final newAccessToken = data['token'];
        final newRefreshToken = data['refreshToken'];

        // Yeni token'ları kaydet
        await saveTokens(newAccessToken, newRefreshToken);
        await _updateLastActivity();

        return newAccessToken;
      }
    } catch (e) {
      print('Refresh token hatası: $e');
    }
    return null;
  }

  // Login fonksiyonu
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      if (!_initialized) {
        await initializeDio();
      }
      // Input validasyonu
      if (email.isEmpty || password.isEmpty) {
        return {'success': false, 'message': 'E-posta ve şifre gereklidir'};
      }

      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'message': 'Geçerli bir e-posta adresi giriniz'
        };
      }

      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email.trim().toLowerCase(), // Normalize et
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final accessToken = data['token'];
        final refreshToken = data['refreshToken'];
        final user = data['user'];

        // Token validasyonu
        if (accessToken == null || refreshToken == null) {
          return {'success': false, 'message': 'Geçersiz sunucu yanıtı'};
        }

        // Token'ları ve kullanıcı bilgilerini kaydet
        await saveTokens(accessToken, refreshToken);
        await saveUserInfo(user);
        await _updateLastActivity();

        // Session timer'ı yeniden başlat
        _startSessionTimer();

        return {'success': true, 'data': data, 'message': 'Giriş başarılı'};
      }
    } catch (e) {
      if (e is DioException) {
        String errorMessage = 'Giriş yapılırken hata oluştu';
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data is String && data.isNotEmpty) {
          errorMessage = data;
        } else if (e.message != null) {
          errorMessage = e.message!;
        }
        return {'success': false, 'message': errorMessage};
      }
      return {'success': false, 'message': 'Bağlantı hatası: $e'};
    }

    return {'success': false, 'message': 'Bilinmeyen hata'};
  }

  // E-posta validasyonu
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Logout fonksiyonu
  Future<void> logout() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken != null) {
        await _dio.post(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (e) {
      print('Logout API hatası: $e');
    } finally {
      // Session timer'ı durdur
      _sessionTimer?.cancel();

      // Local storage'ı temizle
      await _clearAllData();
    }
  }

  // Tüm verileri temizle
  Future<void> _clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userInfoKey);
    await prefs.remove(_lastActivityKey);
    await prefs.remove(_sessionTimeoutKey);
  }

  // Token'ları kaydet (güvenli)
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    if (accessToken.isEmpty || refreshToken.isEmpty) {
      throw Exception('Geçersiz token');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  // Kullanıcı bilgilerini kaydet
  Future<void> saveUserInfo(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userInfoKey, jsonEncode(user));
  }

  // Access token'ı al
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token != null && await _isTokenValid(token)) {
      return token;
    }

    // Geçersiz token'ı temizle
    if (token != null) {
      await prefs.remove(_tokenKey);
    }

    return null;
  }

  // Refresh token'ı al
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  // Kullanıcı bilgilerini al
  Future<Map<String, dynamic>?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userInfoString = prefs.getString(_userInfoKey);
    if (userInfoString != null) {
      try {
        return jsonDecode(userInfoString);
      } catch (e) {
        // Geçersiz JSON'ı temizle
        await prefs.remove(_userInfoKey);
        return null;
      }
    }
    return null;
  }

  // Kullanıcı giriş yapmış mı kontrol et
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    final refreshToken = await getRefreshToken();
    final isExpired = await _isSessionExpired();

    return token != null && refreshToken != null && !isExpired;
  }

  // Kullanıcı bilgilerini al (basit)
  Future<String> getUserName() async {
    final userInfo = await getUserInfo();
    if (userInfo != null) {
      final ad = userInfo['ad'] ?? '';
      final soyad = userInfo['soyad'] ?? '';
      return '$ad $soyad'.trim();
    }
    return 'Kullanıcı';
  }

  // Kullanıcı rolünü al
  Future<String> getUserRole() async {
    final userInfo = await getUserInfo();
    if (userInfo != null) {
      return userInfo['role'] ?? 'User';
    }
    return 'User';
  }

  // Güvenlik durumunu kontrol et
  Future<Map<String, dynamic>> getSecurityStatus() async {
    final isLoggedIn = await this.isLoggedIn();
    final isExpired = await _isSessionExpired();
    final lastActivity = await _getLastActivity();

    return {
      'isLoggedIn': isLoggedIn,
      'isSessionExpired': isExpired,
      'lastActivity': lastActivity,
      'sessionTimeoutMinutes': _sessionTimeoutMinutes,
    };
  }

  // Son aktivite zamanını al
  Future<DateTime?> _getLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActivity = prefs.getString(_lastActivityKey);

    if (lastActivity != null) {
      try {
        return DateTime.parse(lastActivity);
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}
