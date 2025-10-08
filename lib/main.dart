import 'package:admin_web_panel/screens/main_layout.dart';
import 'package:admin_web_panel/services/auth_service.dart';
import 'package:admin_web_panel/middleware/security_middleware.dart';
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Uygulama başlangıç noktası
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Güvenlik middleware'ini başlat
  SecurityMiddleware.initializeSecurityHeaders();

  // AuthService'i initialize et
  final authService = AuthService();
  await authService.initializeDio();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      home: FutureBuilder<bool>(
        future: _checkLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.hasData && snapshot.data == true) {
            return const MainLayout();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }

  Future<bool> _checkLoginStatus() async {
    final authService = AuthService();
    return await authService.isLoggedIn();
  }
}
