import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhtasham_food/ui/role/admin/pages/AksiyaManegment.dart';
import 'package:muhtasham_food/ui/role/admin/pages/BanerScren.dart';
import 'package:muhtasham_food/ui/role/admin/pages/BuyurtnaScren.dart';
import 'package:muhtasham_food/ui/role/admin/pages/CategoryScren.dart';
import 'package:muhtasham_food/ui/role/admin/pages/DashboardScren.dart';
import 'package:muhtasham_food/ui/role/admin/pages/MenuScren.dart';

import '../../../../const/colors/app_color.dart';
import '../../super_admin/services_s/token_service.dart';


class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _selectedIndex = 0;
  int _hoveredNavIndex = -1;

  final List<Map<String, dynamic>> _widgetItems = [
    {'icon': Icons.grid_view_rounded, 'title': 'Dashboard', 'navigatsiya': DashboardHeader()},
    {'icon': Icons.video_collection, 'title': 'Bannerlar', 'navigatsiya': BannerManagement()},
    {'icon': Icons.local_fire_department_rounded, 'title': 'Kategoriya', 'navigatsiya': CategoryManagement()},


    {'icon': Icons.restaurant_menu, 'title': 'Menyu', 'navigatsiya': MenuManagement()},
    {'icon': Icons.pages, 'title': 'Aksiya', 'navigatsiya': AksiyaManagement()},

    {'icon': Icons.assignment, 'title': 'Buyurtmalar', 'navigatsiya': OrdersManagement()},
  ];
  Future<void> _logout() async {
    await TokenService.deleteToken();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8F9FF),
              Color(0xFFF0F3FE),
            ],
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Colors.white,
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
                                color: Colors.blue.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Admin panel',
                                style: TextStyle(
                                  color: Colors.blue,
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

                  // ── NAV ITEMS ────────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _widgetItems.length,
                      itemBuilder: (context, i) {
                        final item = _widgetItems[i];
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
                            onTap: () => setState(() => _selectedIndex = i),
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
                                        fontSize: 16.5,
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
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [AppColors.red, Color(0xFFFF8A80)],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.red.withValues(alpha: 0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        '2',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),]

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
            ),

            Expanded(child: _widgetItems[_selectedIndex]['navigatsiya']),
          ],
        ),
      ),
    );
  }
}