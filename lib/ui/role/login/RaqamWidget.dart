import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../const/colors/app_color.dart';
import '../../../provider/page_provider.dart';
import '../../../provider/phone_provider.dart';

class CallWidget extends ConsumerStatefulWidget {
  const CallWidget({super.key});

  @override
  ConsumerState<CallWidget> createState() => _CallWidgetState();
}

class _CallWidgetState extends ConsumerState<CallWidget> {

  final phoneMask = MaskTextInputFormatter(
    mask: "## ### ## ##",
    filter: {"#": RegExp(r"[0-9]")},
    type: MaskAutoCompletionType.lazy,
  );
  final _phone = TextEditingController();
  final _formKey = GlobalKey<FormState>();



  @override
  Widget build(BuildContext context) {

    return SizedBox(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [

            GestureDetector(
              onTap: () {},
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
            const Text("Parolni tiklash",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary, letterSpacing: -0.8)),
            const SizedBox(height: 6),
            const Text("Telefon raqamingizni kiriting, sizga tasdiqlash kodi yuboriladi",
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
                    child: Icon(Icons.shield_outlined, size: 16, color: AppColors.primary),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text("SMS kod orqali login va parol qayta tiklanadi",
                        style: TextStyle(fontSize: 13, color: AppColors.primary700, height: 1.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            Text(
              "Telefon raqam",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [phoneMask],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Telefon raqamingizni kiriting";
                } else if (!RegExp(
                  r'^\d{2}\s\d{3}\s\d{2}\s\d{2}$',
                ).hasMatch(value)) {
                  return "To‘g‘ri telefon raqam kiriting (+998 90 123 45 67)";
                }
                return null;
              },
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                prefix: Text(
                  "+998 ",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                hintText: "90 123 45 67",
                hintStyle: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 15,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 14, right: 10),
                  child: Icon(
                    Icons.phone_outlined,
                    color: AppColors.slate400,
                    size: 20,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 48),
                labelStyle: TextStyle(color: Colors.red),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 12,
                ),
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
                  fontSize: 11,
                  height: 0.8,
                  color: Colors.red.shade400,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Tugma
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () {
                  final fullPhone = "+998 ${_phone.text.trim()}";
                  ref.read(phoneProvider.notifier).state = fullPhone;
                  ref.read(pageIndexProvider.notifier).state = 2;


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
                    Icon(Icons.send_rounded, size: 18),
                    SizedBox(width: 8),
                    Text("SMS kod yuborish",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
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
