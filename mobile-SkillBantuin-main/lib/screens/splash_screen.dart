import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import 'main_navigation_screen.dart';
import 'onboarding_screen.dart';
import 'role_selection_screen.dart';
import '../widgets/auth_flow_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _sessionService = SessionService();
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final onboardingSeen = await _sessionService.isOnboardingSeen();
    final savedSession = await _authService.getSavedSession();
    if (!mounted) return;

    Widget targetScreen;

    if (savedSession != null) {
      // Validasi token ke server — jangan langsung percaya session lokal.
      // Kalau token sudah tidak valid di DB (misal DB di-reset, server restart),
      // langsung clear session dan paksa login ulang.
      final isTokenValid = await _validateToken(savedSession.token);

      if (isTokenValid) {
        targetScreen = MainNavigationScreen(userRole: savedSession.role);
      } else {
        await _sessionService.clearSession();
        targetScreen = onboardingSeen
            ? const RoleSelectionScreen()
            : const OnboardingScreen();
      }
    } else if (onboardingSeen) {
      targetScreen = const RoleSelectionScreen();
    } else {
      targetScreen = const OnboardingScreen();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => targetScreen),
    );
  }

  /// Cek apakah token masih valid dengan memanggil GET /profile.
  /// Return true jika server merespons 200, false jika 401 atau error lain.
  Future<bool> _validateToken(String token) async {
    try {
      final apiService = ApiService();
      await apiService.get('/profile', token: token);
      return true;
    } catch (_) {
      // 401 UnauthenticatedException atau error lain — anggap token tidak valid
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = authVerticalSpacing(context);

    return Scaffold(
      body: AuthGradientBackground(
        child: SafeArea(
          child: AuthContentContainer(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const AuthBrandMark(size: 108),
                SizedBox(height: spacing),
                const Text(
                  'SkillBantuin',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Cari bantuan. Kerjakan tugas. Pantau progres.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
                SizedBox(height: spacing),
                const AuthGlassCard(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Menyiapkan aplikasi...',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  'Client dan freelancer dalam satu aplikasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.2,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}