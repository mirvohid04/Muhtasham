import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/AdminWidget.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/BuyurtmaWidget.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/DashboardWidget.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/KuryerWidget.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/ReklamaWidget.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/SozlamalarWidget.dart';

import '../../../../const/colors/app_color.dart';
import '../services_s/token_service.dart';

class SuperAdminPage extends StatefulWidget {
  const SuperAdminPage({super.key});

  @override
  State<SuperAdminPage> createState() => _SuperAdminPageState();
}

class _SuperAdminPageState extends State<SuperAdminPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int _selectedIndex = 0;
  late AnimationController _pulseCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  int _hoveredNavIndex = -1;

  Future<void> _switchRole() async {
    final token = await TokenService.getAccessToken();
    if (token == null) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    final parts = token.split('.');
    String payload = parts[1];
    final remainder = payload.length % 4;
    if (remainder != 0) payload += '=' * (4 - remainder);
    final map = jsonDecode(utf8.decode(base64Url.decode(payload)));
    final roles = (map['roles'] as List).map((e) => e.toString()).toList();

    final currentRoute = ModalRoute.of(context)?.settings.name;

    if (currentRoute == '/super_admin' && roles.contains('ROLE_ADMIN')) {
      Navigator.of(context).pushReplacementNamed('/admin');
    } else if (currentRoute == '/admin' && roles.contains('ROLE_SUPERADMIN')) {
      Navigator.of(context).pushReplacementNamed('/super_admin');
    }
    // Role bitta bo'lsa — hech narsa qilmaydi ✅
  }

  Future<void> _logout() async {
    await TokenService.deleteToken();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  final List<Map<String, dynamic>> _navItems = const [
    {
      'icon': Icons.grid_view_rounded,
      'title': 'Dashboard',
      'navigatsiya': DashboardWidget(),
    },
    // {'icon': Icons.storefront_rounded, 'title': 'Filiallar','navigatsiya':FiliallarWidget()},
    {
      'icon': Icons.manage_accounts_rounded,
      'title': 'Adminlar',
      'navigatsiya': AdminlarWidget(),
    },
    {
      'icon': Icons.delivery_dining_rounded,
      'title': 'Kuryerlar',
      'navigatsiya': KuryerlarWidget(),
    },

    //  {'icon': Icons.group, 'title': 'Mijozlar','navigatsiya':MijozlarWidget()},
    {
      'icon': Icons.receipt_long_rounded,
      'title': 'Buyurtmalar',
      'navigatsiya': BuyurtmalarWidget(),
    },
    // {'icon': Icons.support_agent_rounded, 'title': 'Murojaatlar','navigatsiya':MurojaatlarWidget()},
    {
      'icon': Icons.campaign_rounded,
      'title': 'Reklama',
      'navigatsiya': ReklamaWidget(),
    },
    //  {'icon': Icons.bar_chart_rounded, 'title': 'Hisobot','navigatsiya':HisobotWidget()},
    {
      'icon': Icons.tune_rounded,
      'title': 'Sozlamalar',
      'navigatsiya': SozlamalarWidget(),
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // App backgroundda yoki yopilayotganda animatsiyalarni to'xtatish
      _pulseCtrl.stop();
    } else if (state == AppLifecycleState.resumed) {
      // App qayta ochilganda animatsiyalarni davom ettirish
      if (!_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _selectPage(int index) {
    if (!mounted) return;
    setState(() => _selectedIndex = index);
    _fadeCtrl.reset();
    _fadeCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _navItems[_selectedIndex]['navigatsiya'],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _switchRole,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.primary600],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 0,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Muhtasham",
                      style: GoogleFonts.arvo(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child:  Text(
                        'Super Admin panel',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── DIVIDER ──────────────────────────────────
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.border,
                  Colors.transparent,
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _navItems.length,
              itemBuilder: (context, i) {
                final item = _navItems[i];
                final isSelected = _selectedIndex == i;
                final isHovered = _hoveredNavIndex == i;

                return MouseRegion(
                  onEnter: (_) {
                    if (mounted) setState(() => _hoveredNavIndex = i);
                  },
                  onExit: (_) {
                    if (mounted) setState(() => _hoveredNavIndex = -1);
                  },
                  cursor: SystemMouseCursors.click,

                  child: GestureDetector(
                    onTap: () => _selectPage(i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            AppColors.primary.withValues(alpha: 0.12),
                            AppColors.primary.withValues(alpha: 0.05),
                          ],
                        )
                            : null,
                        color: isSelected
                            ? null
                            : isHovered
                            ? AppColors.slate100
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.25)
                              : Colors.transparent,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : isHovered
                                  ? AppColors.slate200
                                  : AppColors.slate100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item['icon'],
                              size: 20,
                              color: isSelected
                                  ? AppColors.primary
                                  : isHovered
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item['title'],
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary800
                                    : isHovered
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontSize: 15.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                          if (item['title'] == 'Buyurtmalar')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.red.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                '12',
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: _logout,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withBlue(180),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Shodiyev Mirvohid',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.border.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.textSecondary,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
