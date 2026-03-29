import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import 'const/colors/app_color.dart';

class Dg extends StatefulWidget {
  const Dg({super.key});

  @override
  State<Dg> createState() => _DgState();
}

class _DgState extends State<Dg> {
  final phoneMask = MaskTextInputFormatter(
    mask: "## ### ## ##",
    filter: {"#": RegExp(r"[0-9]")},
    type: MaskAutoCompletionType.lazy,
  );
  final _phone = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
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
        ],
      ),
    );
  }
}
