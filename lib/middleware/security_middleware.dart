import 'dart:html' as html;

class SecurityMiddleware {
  static void initializeSecurityHeaders() {
    // Content Security Policy (CSP) header'ı ekle
    _addCSPHeader();

    // Diğer güvenlik header'larını ekle
    _addSecurityHeaders();

    // XSS koruması için input sanitization
    _setupXSSProtection();
  }

  static void _addCSPHeader() {
    // Runtime origin'i al ve connect-src'ye ekle
    final origin = html.window.location.origin;
    final csp = [
      "default-src 'self'",
      "script-src 'self' 'unsafe-inline' 'unsafe-eval'",
      "style-src 'self' 'unsafe-inline'",
      "font-src 'self'",
      "img-src 'self' data:",
      "connect-src 'self' $origin $origin/api ws: wss:",
      "frame-ancestors 'none'",
      "base-uri 'self'",
      "form-action 'self'",
    ].join('; ');

    // CSP header'ını meta tag olarak ekle
    final meta = html.MetaElement()
      ..httpEquiv = 'Content-Security-Policy'
      ..content = csp;

    html.document.head?.append(meta);
  }

  static void _addSecurityHeaders() {
    // X-Frame-Options header'ı
    final xFrameOptions = html.MetaElement()
      ..httpEquiv = 'X-Frame-Options'
      ..content = 'DENY';

    // X-Content-Type-Options header'ı
    final xContentTypeOptions = html.MetaElement()
      ..httpEquiv = 'X-Content-Type-Options'
      ..content = 'nosniff';

    // X-XSS-Protection header'ı
    final xXSSProtection = html.MetaElement()
      ..httpEquiv = 'X-XSS-Protection'
      ..content = '1; mode=block';

    // Referrer-Policy header'ı
    final referrerPolicy = html.MetaElement()
      ..name = 'referrer'
      ..content = 'strict-origin-when-cross-origin';

    html.document.head?.append(xFrameOptions);
    html.document.head?.append(xContentTypeOptions);
    html.document.head?.append(xXSSProtection);
    html.document.head?.append(referrerPolicy);
  }

  static void _setupXSSProtection() {
    // Input alanlarına XSS koruması ekle
    html.document.addEventListener('input', (event) {
      final target = event.target as html.InputElement?;
      if (target != null && target.value != null) {
        // HTML tag'lerini temizle
        target.value = _sanitizeInput(target.value!);
      }
    });
  }

  static String _sanitizeInput(String input) {
    // HTML tag'lerini kaldır
    return input.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  // CSRF token oluştur
  static String generateCSRFToken() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    final token = _hashString(random);
    return token;
  }

  // Basit hash fonksiyonu
  static String _hashString(String input) {
    int hash = 0;
    for (int i = 0; i < input.length; i++) {
      final char = input.codeUnitAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & hash; // 32-bit integer'a dönüştür
    }
    return hash.abs().toString();
  }

  // Input validasyonu
  static bool isValidInput(String input, {int maxLength = 1000}) {
    if (input.length > maxLength) return false;

    // Tehlikeli karakterleri kontrol et
    final dangerousPatterns = [
      RegExp(r'<script', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false),
      RegExp(r'data:text/html', caseSensitive: false),
    ];

    for (final pattern in dangerousPatterns) {
      if (pattern.hasMatch(input)) return false;
    }

    return true;
  }

  // E-posta validasyonu
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    return emailRegex.hasMatch(email);
  }

  // Şifre güvenlik kontrolü
  static Map<String, bool> validatePassword(String password) {
    return {
      'length': password.length >= 8,
      'uppercase': password.contains(RegExp(r'[A-Z]')),
      'lowercase': password.contains(RegExp(r'[a-z]')),
      'number': password.contains(RegExp(r'[0-9]')),
      'special': password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
    };
  }

  // Güvenli logout
  static void secureLogout() {
    // Local storage'ı temizle
    html.window.localStorage.clear();
    html.window.sessionStorage.clear();

    // Cookie'leri temizle
    _clearCookies();

    // Sayfayı yenile
    html.window.location.reload();
  }

  // Cookie'leri temizle
  static void _clearCookies() {
    final cookies = html.document.cookie?.split(';') ?? [];
    for (final cookie in cookies) {
      final eqPos = cookie.indexOf('=');
      final name =
          eqPos > -1 ? cookie.substring(0, eqPos).trim() : cookie.trim();
      html.document.cookie =
          '$name=;expires=Thu, 01 Jan 1970 00:00:00 GMT;path=/';
    }
  }

  // Güvenlik durumunu kontrol et
  static Map<String, dynamic> getSecurityStatus() {
    return {
      'cspEnabled': _isCSPEnabled(),
      'httpsEnabled': html.window.location.protocol == 'https:',
      'localStorageAvailable': _isLocalStorageAvailable(),
      'sessionStorageAvailable': _isSessionStorageAvailable(),
    };
  }

  static bool _isCSPEnabled() {
    return html.document
            .querySelector('meta[http-equiv="Content-Security-Policy"]') !=
        null;
  }

  static bool _isLocalStorageAvailable() {
    try {
      html.window.localStorage['test'] = 'test';
      html.window.localStorage.remove('test');
      return true;
    } catch (e) {
      return false;
    }
  }

  static bool _isSessionStorageAvailable() {
    try {
      html.window.sessionStorage['test'] = 'test';
      html.window.sessionStorage.remove('test');
      return true;
    } catch (e) {
      return false;
    }
  }
}
