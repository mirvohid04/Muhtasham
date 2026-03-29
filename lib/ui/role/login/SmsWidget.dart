import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timer_countdown/flutter_timer_countdown.dart';
import 'package:pinput/pinput.dart';


import '../../../const/colors/app_color.dart';
import '../../../provider/page_provider.dart';
import '../../../provider/phone_provider.dart';

class SmsLoginPage extends ConsumerStatefulWidget {
  const SmsLoginPage({super.key, });

  @override
  ConsumerState<SmsLoginPage> createState() => _SmsLoginPageState();
}

class _SmsLoginPageState extends ConsumerState<SmsLoginPage> {
  late String ponenomper=ref.read(phoneProvider);
  String get last4 =>
  ponenomper.replaceAll(" ", "")
          .substring(ponenomper.replaceAll(" ", "").length - 4);

  final _formKey = GlobalKey<FormState>();
  DateTime? _endTime;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _endTime = DateTime.now().add(const Duration(minutes: 2));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Orqaga tugmasi — CallWidget uslubida
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back_ios_rounded,
                    size: 14, color: AppColors.primary),
                SizedBox(width: 4),
                Text(
                  "Orqaga",
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sarlavha
          const Text(
            "Kodni tasdiqlash",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              text: "***",
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              children: [
                TextSpan(text: last4),
                const TextSpan(
                    text:
                    " raqamli telefonigizga tasdiqlash kodi yuborildi"),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Info banner — CallWidget uslubida
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.mark_email_read_outlined,
                      size: 16, color: AppColors.primary),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "5 xonali kodni SMS xabardan ko'chirib kiriting",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary700,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Label
          const Text(
            "Tasdiqlash kodi",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 12),

          // Pinput
          Form(
            key: _formKey,
            child: Pinput(
              length: 5,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Kod kiriting!";
                } else if (value.length < 5) {
                  return "Kodni to'liq kiriting!";
                } else if (value != "12345") {
                  return "Noto'g'ri kod!";
                }
                return null;
              },
              defaultPinTheme: PinTheme(
                textStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
              ),
              focusedPinTheme: PinTheme(
                textStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.primary, width: 1.8),
                ),
              ),
              submittedPinTheme: PinTheme(
                textStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.primary, width: 1.8),
                ),
              ),
              errorPinTheme: PinTheme(
                textStyle: const TextStyle(fontSize: 18),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border:
                  Border.all(color: Colors.red.shade300, width: 1),
                ),
              ),
              errorTextStyle: TextStyle(
                color: Colors.red.shade400,
                fontSize: 11,
                height: 0.8,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Taymer yoki qayta yuborish
          Align(
            alignment: Alignment.center,
            child: _isFinished
                ? GestureDetector(
              onTap: () {
                setState(() {
                  _isFinished = false;
                  _endTime = DateTime.now()
                      .add(const Duration(minutes: 2));
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.primary
                          .withValues(alpha: 0.25)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text(
                      "Qayta yuborish",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined,
                    size: 15, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                TimerCountdown(
                  endTime: _endTime ??
                      DateTime.now()
                          .add(const Duration(minutes: 2)),
                  format: CountDownTimerFormat.minutesSeconds,
                  enableDescriptions: false,
                  spacerWidth: 1,
                  timeTextStyle: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w400,
                  ),
                  onEnd: () {
                    setState(() {
                      _isFinished = true;
                    });
                  },
                  colonsTextStyle: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Tasdiqlash tugmasi — CallWidget uslubida
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: () {
                ref.read(pageIndexProvider.notifier).state = 3;

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_outlined, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Tasdiqlash",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          Center(
            child: Text(
              "© 2025 Restoran Admin Panel",
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}