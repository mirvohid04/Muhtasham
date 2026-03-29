import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muhtasham_food/ui/role/login/LoginWidget.dart';
import 'package:muhtasham_food/ui/role/login/RaqamWidget.dart';
import 'package:muhtasham_food/ui/role/login/RestartLoginWidget.dart';
import 'package:muhtasham_food/ui/role/login/SmsWidget.dart';

import '../../../const/colors/app_color.dart';
import '../../../provider/page_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> with TickerProviderStateMixin {

  final  _pageController=PageController();


  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _waveController;

  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _waveAnim;




  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _waveAnim = CurvedAnimation(parent: _waveController, curve: Curves.linear);
    Future.delayed(const Duration(milliseconds: 200), () {
      _fadeController.forward();
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _waveController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    ref.listen(pageIndexProvider, (previous, next) {
      _pageController.jumpToPage(next);
    });

    return Scaffold(
      backgroundColor: AppColors.bg,
      body:Row(
        children: [
          // LEFT PANEL
          Expanded(
            flex: 5,
            child: AnimatedBuilder(
              animation: _waveAnim,
              builder: (context, child) {
                return Container(
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0F5132),
                        Color(0xFF16A34A),
                        Color(0xFF1BC261),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Logo icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: AppColors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Xush kelibsiz",
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Restoran\nAdmin Panel",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 40,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Buyurtmalar, menyu va xodimlarni\nbitta paneldan boshqaring.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.75),
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // RIGHT PANEL
          Expanded(
            flex: 7,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 540,maxHeight: 495),
                   // height: 800,

                    child: PageView(
                      physics: NeverScrollableScrollPhysics(),
                      controller: _pageController,
                      children: [
                        LoginWidget(),
                        CallWidget(),
                        SmsLoginPage( ),

                        ResLoginWidget()

                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ) ,
    );
  }



  




}