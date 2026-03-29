import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:muhtasham_food/ui/role/super_admin/services_s/token_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    // Animatsiya tugagach role tekshir
    Future.delayed(const Duration(milliseconds: 2000), _checkRoleAndNavigate);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkRoleAndNavigate() async {
    if (!mounted) return;

    final hasToken = await TokenService.hasToken();

    if (!hasToken) {
      // Token yo'q → Login
      _goTo('/login');
      return;
    }

    // Token bor → role ni decode qil
    final token = await TokenService.getAccessToken();
    final role = _getRoleFromToken(token);

    if (role == 'ROLE_SUPERADMIN') {
      _goTo('/super_admin');
    } else if (role == 'ROLE_ADMIN') {
      _goTo('/admin');
    } else {
      // Noma'lum role → Login ga
      await TokenService.deleteToken();
      _goTo('/login');
    }
  }

  /// JWT token ni decode qilib roles ni oladi
  String _getRoleFromToken(String? token) {
    if (token == null) return '';
    try {
      final parts = token.split('.');
      if (parts.length != 3) return '';

      // Base64 decode (padding qo'shish kerak)
      String payload = parts[1];
      final remainder = payload.length % 4;
      if (remainder != 0) payload += '=' * (4 - remainder);

      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> json = jsonDecode(decoded);

      final roles = json['roles'];
      if (roles is List && roles.isNotEmpty) {
        // ROLE_SUPERADMIN bo'lsa superadmin, aks holda admin
        if (roles.contains('ROLE_SUPERADMIN')) return 'ROLE_SUPERADMIN';
        if (roles.contains('ROLE_ADMIN')) return 'ROLE_ADMIN';
      }
      return '';
    } catch (_) {
      return '';
    }
  }

  void _goTo(String route) {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1BC261), // AppColors.primary
      body: FadeTransition(
        opacity: _fadeAnim,
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Logo ────────────────────────────────────────────────
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    size: 56,
                    color: Color(0xFF1BC261),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Nom ─────────────────────────────────────────────────
                const Text(
                  'MUHTASHAM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'FOOD',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 48),

                // ── Loading ──────────────────────────────────────────────
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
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