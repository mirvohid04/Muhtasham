import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../const/colors/app_color.dart';
import '../../../provider/page_provider.dart';
import '../admin/service/auth_servace.dart';
import '../super_admin/services_s/token_service.dart';

class LoginWidget extends ConsumerStatefulWidget {
  const LoginWidget({super.key});

  @override
  ConsumerState<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends ConsumerState<LoginWidget> {
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final result = await _authService.adminSignIn(
        username: _username.text,
        password: _password.text,
      );

      if (result['success'] == true) {
        final accessToken = result['data']['accessToken'] as String;
        final refreshToken = result['data']['refreshToken'] as String;

        await TokenService.saveToken(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        if (!mounted) return;

        final roles = _getRolesFromToken(accessToken);

        if (roles.contains('ROLE_SUPERADMIN') && roles.contains('ROLE_ADMIN')) {
          // Ikkala role ham bor → dialog
          _showRoleDialog();
        } else if (roles.contains('ROLE_SUPERADMIN')) {
          Navigator.of(context).pushReplacementNamed('/super_admin');
        } else if (roles.contains('ROLE_ADMIN')) {
          Navigator.of(context).pushReplacementNamed('/admin');
        } else {
          _showSnack("Noma'lum role, administratorga murojaat qiling");
        }
      } else {
        _showSnack(result['message'] ?? 'Login yoki parol xato');
      }
    } catch (e) {
      _showSnack('Xatolik: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── JWT dan roles olish ──────────────────────────────────────────────────
  List<String> _getRolesFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return [];

      String payload = parts[1];
      final remainder = payload.length % 4;
      if (remainder != 0) payload += '=' * (4 - remainder);

      final decoded = utf8.decode(base64Url.decode(payload));
      final map = jsonDecode(decoded) as Map<String, dynamic>;

      final roles = map['roles'];
      if (roles is List) return roles.map((e) => e.toString()).toList();
      return [];
    } catch (_) {
      return [];
    }
  }

  void _showRoleDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 500,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.green)
                  ),
                  child: Icon(
                    Icons.switch_account_rounded,
                    color: Colors.green,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Rolni tanlang',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Qaysi rol bilan kirishni xohlaysiz?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),

                _roleButton(
                  icon: Icons.admin_panel_settings_rounded,
                  label: 'Super Admin',
                  description: "To'liq boshqaruv huquqi",
                  color: AppColors.primary600,
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).pushReplacementNamed('/super_admin');
                  },
                ),
                const SizedBox(height: 16),

                _roleButton(
                  icon: Icons.manage_accounts_rounded,
                  label: 'Admin',
                  description: 'Cheklangan boshqaruv huquqi',
                  color: const Color(0xFF2196f9),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).pushReplacementNamed('/admin');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleButton({
    required IconData icon,
    required String label,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ─── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300,width: 1),
        borderRadius: BorderRadius.circular(20),
        color: Colors.white
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30,horizontal: 60),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Hisobga kirish",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Admin profilingizga kirish uchun ma'lumotlarni kiriting",
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 36),

              // ── Username ──────────────────────────────────────────────────
              const Text(
                "Foydalanuvchi nomi",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _username,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._]')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return "Foydalanuvchi nomini kiriting";
                  if (v.length < 3) return "Username kamida 3 ta belgidan iborat bo'lsin";
                  return null;
                },
                style: const TextStyle(
                    fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
                decoration: _inputDecoration(
                  hint: "Username",
                  icon: Icons.person_outline,
                ),
              ),
              const SizedBox(height: 22),

              // ── Password ──────────────────────────────────────────────────
              const Text(
                "Password",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _password,
                obscureText: _obscurePassword,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Passwordni kiriting";
                  if (v.length < 4) return "Passwordni kamida 4 ta belgidan iborat bo'lsin";
                  return null;
                },
                style: const TextStyle(
                    fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
                decoration: _inputDecoration(
                  hint: "Password",
                  icon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.slate400,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Parolni tiklash ───────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.info_outline_rounded,
                        size: 16, color: Colors.red),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        ref.read(pageIndexProvider.notifier).state = 1;
                      },
                      child: Text.rich(
                        TextSpan(
                          text: "Login yoki parolni unutdingizmi? ",
                          style: const TextStyle(
                              fontSize: 13.5, color: AppColors.textSecondary),
                          children: [
                            TextSpan(
                              text: "Telefon raqam orqali tiklang",
                              recognizer: TapGestureRecognizer(),
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // ── Kirish tugmasi ────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary300,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login_rounded, size: 20),
                      SizedBox(width: 8),
                      Text("Kirish",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              Center(
                child: GestureDetector(
                  onTap: _showRoleDialog,
                  child: Text(
                    "© 2025 Restoran Admin Panel",
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Input decoration helper ──────────────────────────────────────────────
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 14, right: 10),
        child: Icon(icon, color: AppColors.slate400, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: suffixIcon,
      isDense: true,
      contentPadding:
      const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.8),
      ),
      errorStyle: TextStyle(
          fontSize: 11, height: 0.8, color: Colors.red.shade400),
    );
  }
}