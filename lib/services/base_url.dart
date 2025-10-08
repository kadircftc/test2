import 'dart:html' as html;

class BaseUrl {
  static String get baseUrl {
    final origin = html.window.location.origin; // http://localhost:8081 gibi
    return '$origin/api';
  }
}
