import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../const/colors/app_color.dart';
import '../../../provider/page_provider.dart';

class ResLoginWidget extends ConsumerStatefulWidget {
  const ResLoginWidget({super.key});

  @override
  ConsumerState<ResLoginWidget> createState() => _ResLoginWidgetState();
}

class _ResLoginWidgetState extends ConsumerState<ResLoginWidget> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _username.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 14, right: 10),
        child: Icon(icon, color: AppColors.slate400, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: suffix,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.8),
      ),
      errorStyle: TextStyle(fontSize: 11, height: 0.8, color: Colors.red.shade400),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Orqaga
            GestureDetector(
              onTap: () {
                ref.read(pageIndexProvider.notifier).state = 2;
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_ios_rounded, size: 14, color: AppColors.primary),
                  SizedBox(width: 4),
                  Text("Orqaga",
                      style: TextStyle(fontSize: 13, color: AppColors.primary,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Header
            const Text("Yangi ma'lumotlar",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary, letterSpacing: -0.8)),
            const SizedBox(height: 6),
            const Text("Yangi login va parol o'rnating",
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 24),

            // Info banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.lock_reset_rounded, size: 16, color: AppColors.primary),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text("Eski login va parolingizni yangilashtiring",
                        style: TextStyle(fontSize: 13, color: AppColors.primary700, height: 1.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Username
            const Text("Yangi foydalanuvchi nomi",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary, letterSpacing: 0.1)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _username,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._]')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) return "Foydalanuvchi nomini kiriting";
                if (value.length < 3) return "Username kamida 3 ta belgidan iborat bo'lsin";
                return null;
              },
              style: const TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
              decoration: _inputDecoration(hint: "Username", icon: Icons.person_outline),
            ),
            const SizedBox(height: 18),

            // Yangi parol
            const Text("Yangi parol",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary, letterSpacing: 0.1)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _newPassword,
              obscureText: _obscureNew,
              validator: (value) {
                if (value == null || value.isEmpty) return "Yangi parolni kiriting";
                if (value.length < 4) return "Parol kamida 4 ta belgidan iborat bo'lsin";
                return null;
              },
              style: const TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
              decoration: _inputDecoration(
                hint: "Yangi parol",
                icon: Icons.lock_outline,
                suffix: IconButton(
                  icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.slate400),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Parolni takrorlang
            const Text("Parolni takrorlang",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary, letterSpacing: 0.1)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmPassword,
              obscureText: _obscureConfirm,
              validator: (value) {
                if (value == null || value.isEmpty) return "Parolni takrorlang";
                if (value != _newPassword.text) return "Parollar mos kelmadi";
                return null;
              },
              style: const TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
              decoration: _inputDecoration(
                hint: "Parolni takrorlang",
                icon: Icons.lock_outline,
                suffix: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.slate400),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Saqlash tugmasi
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // saqlash logikasi
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded, size: 18),
                    SizedBox(width: 8),
                    Text("Saqlash", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            Center(
              child: Text("© 2025 Restoran Admin Panel",
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ),
          ],
        ),
      ),
    );
  }
}