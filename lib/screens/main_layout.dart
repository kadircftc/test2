import 'package:admin_web_panel/screens/control_screen.dart';
import 'package:admin_web_panel/screens/login_screen.dart';
import 'package:admin_web_panel/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

// Ana düzen ekranı stateful widget'ı
class MainLayout extends StatefulWidget {
  const MainLayout({Key? key}) : super(key: key);

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

// Ana düzen ekranı state sınıfı
class _MainLayoutState extends State<MainLayout> {
  // Seçili menü öğesi indeksi
  int _selectedIndex = 0;

  // Ekran widget'ları listesi
  final List<Widget> _screens = [
    DashboardScreen(),
    ControlScreen(),
  ];

  // UI oluşturma metodu
  @override
  Widget build(BuildContext context) {
    // Ekran genişliğine göre responsive tasarım
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      body: Row(
        children: [
          // Sol menü çubuğu
          Container(
            width: isSmallScreen ? 90 : 150,
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Logo ve başlık bölümü
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F172A),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo container'ı
                      Container(
                        width: isSmallScreen ? 50 : 60,
                        height: isSmallScreen ? 50 : 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Image.asset(
                            "assets/logo/BanuLogo.png",
                            width: isSmallScreen ? 30 : 40,
                            height: isSmallScreen ? 30 : 40,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      // Üniversite adı (küçük ekranda gizli)
                      if (!isSmallScreen)
                        const Text(
                          'Bandırma\nOnyedi Eylül\nÜniversitesi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 12.0),
                    decoration: BoxDecoration(
                      color: Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      "Banü DDO",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Menü öğeleri
                Expanded(
                  child: Column(
                    children: [
                      ListView(
                        shrinkWrap: true,
                        children: [
                          const SizedBox(height: 20),
                          // Dashboard menü öğesi
                          _buildMenuItem(
                            icon: Icons.dashboard,
                            label: 'Dashboard',
                            index: 0,
                            isSmallScreen: isSmallScreen,
                          ),
                          const SizedBox(height: 12),
                          _buildMenuItem(
                              icon: Icons.control_camera,
                              label: "Kontrol",
                              index: 1,
                              isSmallScreen: isSmallScreen),
                        ],
                      ),
                      const Spacer(),
                      // Çıkış menü öğesi
                      _buildMenuItem(
                        icon: Icons.logout,
                        label: 'Çıkış',
                        index: -1, // Special index for logout
                        isSmallScreen: isSmallScreen,
                        onTap: () async {
                          await _logout();
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Dikey ayırıcı
          const VerticalDivider(thickness: 1, width: 1),
          // Ana içerik alanı
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC),
              child: _selectedIndex >= 0 && _selectedIndex < _screens.length
                  ? _screens[_selectedIndex]
                  : const SizedBox(), // Fallback for invalid index
            ),
          ),
        ],
      ),
    );
  }

  // Logout metodu
  Future<void> _logout() async {
    try {
      final authService = AuthService();
      await authService.logout();

      // Login ekranına yönlendir
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Çıkış yapılırken hata oluştu: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Menü öğesi oluşturma metodu
  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSmallScreen,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: _selectedIndex == index
              ? const Color(0xFF0F172A)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: isSmallScreen
            ? Icon(
                icon,
                color: Colors.white,
                size: 20,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
