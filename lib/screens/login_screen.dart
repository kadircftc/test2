import 'package:admin_web_panel/constants/scaling.dart';
import 'package:admin_web_panel/screens/main_layout.dart';
import 'package:admin_web_panel/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  late ScalingUtil _scalingUtil;

  @override
  void initState() {
    super.initState();
    _scalingUtil = ScalingUtil();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveUserInfo(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', userData['email'] ?? '');
    await prefs.setString('user_ad', userData['ad'] ?? '');
    await prefs.setString('user_soyad', userData['soyad'] ?? '');
  }

  @override
  Widget build(BuildContext context) {
    _scalingUtil.init(context);
    final maxWidth = _scalingUtil.constrainWidth(maxWidth: 400);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: maxWidth,
            padding: EdgeInsets.all(_scalingUtil.radius(32)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_scalingUtil.radius(16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/logo/BanuLogo.png",
                  width: _scalingUtil.iconSize(100),
                  height: _scalingUtil.iconSize(100),
                ),
                SizedBox(height: _scalingUtil.padding(top: 16).top),
                Text(
                  "BANÜ GÜVENLİK SHİFT UYGULAMASI",
                  style: TextStyle(
                    fontSize: _scalingUtil.fontSize(22),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF3A3A6A),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: _scalingUtil.padding(top: 32).top),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "E-Posta",
                    labelStyle: TextStyle(
                      color: Colors.grey[700],
                      fontSize: _scalingUtil.fontSize(15),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: Colors.grey[600],
                      size: _scalingUtil.iconSize(22),
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Color(0xFF3A3A6A),
                        width: 2,
                      ),
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.2,
                      ),
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                  ),
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: _scalingUtil.fontSize(15),
                  ),
                ),
                SizedBox(height: _scalingUtil.padding(top: 18).top),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    labelStyle: TextStyle(
                      color: Colors.grey[700],
                      fontSize: _scalingUtil.fontSize(15),
                    ),
                    prefixIcon: Icon(
                      Icons.lock,
                      color: Colors.grey[600],
                      size: _scalingUtil.iconSize(22),
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Color(0xFF3A3A6A),
                        width: 2,
                      ),
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.2,
                      ),
                      borderRadius:
                          BorderRadius.circular(_scalingUtil.radius(8)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                  ),
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: _scalingUtil.fontSize(15),
                  ),
                ),
                SizedBox(height: _scalingUtil.padding(top: 28).top),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3A3A6A),
                      padding: EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(_scalingUtil.radius(6)),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () async {
                      final email = emailController.text.trim();
                      final password = passwordController.text.trim();

                      if (email.isEmpty || password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lütfen e-posta ve şifre giriniz.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      // Loading göster
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );

                      final authService = AuthService();
                      await authService.initializeDio();
                      try {
                        final result = await authService.login(email, password);

                        // Loading'i kapat
                        Navigator.of(context).pop();

                        if (result['success']) {
                          final userName = await authService.getUserName();

                          // Başarılı giriş mesajı
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Hoşgeldiniz, $userName!'),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 2),
                            ),
                          );

                          // Ana ekrana yönlendir
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainLayout(),
                            ),
                          );
                        } else {
                          String errorMsg =
                              result['message'] ?? 'Giriş başarısız';

                          // JSON hata mesajını parse et
                          try {
                            final errJson = jsonDecode(errorMsg);
                            if (errJson is Map && errJson['message'] != null) {
                              errorMsg = errJson['message'].toString();
                            }
                          } catch (_) {
                            // JSON parse edilemezse orijinal mesajı kullan
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(errorMsg),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } catch (e) {
                        // Loading'i kapat
                        Navigator.of(context).pop();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Bağlantı hatası: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Text(
                      'Giriş Yap',
                      style: TextStyle(
                        fontSize: _scalingUtil.fontSize(17),
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Log {
  final int id;
  final String user;
  final String action;
  final String date;

  Log(
      {required this.id,
      required this.user,
      required this.action,
      required this.date});

  factory Log.fromJson(Map<String, dynamic> json) => Log(
        id: json['id'],
        user: json['user'],
        action: json['action'],
        date: json['date'],
      );
}
