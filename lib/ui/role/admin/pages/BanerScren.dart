// lib/features/banner/presentation/pages/banner_management.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:muhtasham_food/ui/role/admin/widget/ProfilIconWidget.dart';

import '../../../../const/colors/app_color.dart';
import '../models/banner_model.dart';
import '../service/banner_service.dart';
import '../service/file_service.dart';

String _safeDate(String? date) {
  if (date == null || date.isEmpty) return "Noma'lum";
  return date.length >= 10 ? date.substring(0, 10) : date;
}

class BannerManagement extends StatefulWidget {
  const BannerManagement({super.key});

  @override
  State<BannerManagement> createState() => _BannerManagementState();
}

class _BannerManagementState extends State<BannerManagement>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  int _hoveredIndex = -1;
  String _selectedFilter = 'Barchasi';
  String _viewMode = 'grid';

  // ✅ STATIC BANNERLAR UCHUN LOCAL STATE
  List<BannerModel> _banners = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pulseController.repeat(reverse: true);
      _loadStaticBanners();
    });
  }

  // ✅ STATIC BANNERLARNI YUKLASH

  Future<void> _loadStaticBanners() async {
    if (_banners.isEmpty) {
      // Birinchi marta — to'liq yuklash
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      try {
        final data = await BannerService().getAllBanners();
        if (!mounted) return;
        setState(() => _banners = data);
        _fadeController.forward();
      } catch (e) {
        if (!mounted) return;
        setState(
          () => _errorMessage = e.toString().replaceAll('Exception: ', ''),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      // Keyingi marta — loading ko'rsatmasdan fon da yangilash
      try {
        final data = await BannerService().getAllBanners();
        if (!mounted) return;
        setState(() => _banners = data);
      } catch (_) {}
    }
  }

  List<BannerModel> get _activeBanners =>
      _banners.where((b) => b.isActive == true).toList();

  List<BannerModel> get _inactiveBanners =>
      _banners.where((b) => b.isActive == false).toList();

  List<BannerModel> get _expiredBanners => _banners.where((b) {
    final date = DateTime.tryParse(b.expiresAt);
    return date != null && date.isBefore(DateTime.now());
  }).toList();

  List<BannerModel> _filteredBanners() {
    switch (_selectedFilter) {
      case 'Faol':
        return _activeBanners;
      case 'Faol emas':
        return _inactiveBanners;
      default:
        return _banners;
    }
  }

  // ✅ BANNER QO'SHISH

  // ✅ BANNER O'CHIRISH

  Future<void> _deleteBanner(String id) async {
    // ✅ Darhol UIdan olib tashlash
    setState(() => _banners.removeWhere((b) => b.id == id));
    try {
      await BannerService().deleteBanner(id);
    } catch (e) {
      // Xato bo'lsa qayta yuklash
      _loadStaticBanners();
      _showSnack(
        e.toString().replaceAll('Exception: ', ''),
        AppColors.error,
        Icons.error_rounded,
      );
    }
  }

  @override
  void dispose() {
    _pulseController.stop();
    _fadeController.stop();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final crossAxisCount = size.width > 1400 ? 4 : (size.width > 1100 ? 3 : 2);

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          _buildTopBar(),

          Expanded(
            child: _isLoading
                ? Center(
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(),
                    ),
                  )
                : FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        _buildStatsStrip(),
                        if (_banners.isEmpty)
                          Expanded(
                            child: Center(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border)
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 30,horizontal: 40),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(alpha: 0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.video_collection,
                                          size: 28,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Text qismi
                                      Text(
                                        "Banner mavjud emas",
                                        style: TextStyle(
                                          color: Colors.grey.shade800,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // Tugma - kattaroq va primary rangda
                                      SizedBox(
                                        width: 220,
                                        child: ElevatedButton.icon(
                                          onPressed:_showAddBannerDialog,
                                          icon: const Icon(Icons.add, size: 20),
                                          label: const Text(
                                            "Banner qo'shish",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary, // Primary rang
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14, // Vertikal paddingni oshirdim
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            elevation: 0,
                                            minimumSize: const Size(double.infinity, 48), // Minimal balandlik
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )

                        else
                          _buildContent(crossAxisCount),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bannerlar',
                      style: GoogleFonts.arvo(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),

                    if (_isLoading)
                      Text(
                        'Yuklanmoqda...',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    else if (_banners.isEmpty)
                      Text(
                        'Banner mavjud emas',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    else
                      Text(
                        'Jami ${_banners.length} ta banner',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),

                const Spacer(),

                // Grid / List toggle
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      _toggleBtn(
                        icon: Icons.grid_view_rounded,
                        active: _viewMode == 'grid',
                        onTap: () => setState(() => _viewMode = 'grid'),
                      ),
                      _toggleBtn(
                        icon: Icons.view_list_rounded,
                        active: _viewMode == 'list',
                        onTap: () => setState(() => _viewMode = 'list'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Yangi banner tugmasi
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _showAddBannerDialog,
                    child: Container(
                      padding: const EdgeInsets.only(
                        top: 9,bottom: 9,left: 10,right: 14,

                      ),
                      decoration: BoxDecoration(
                          color: AppColors.primary,

                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Yangi banner',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Ajratgich chiziq
                Container(width: 1, height: 30, color: AppColors.border),
                const SizedBox(width: 14),

                // Profil (notification + avatar)
                const ProfilIconWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(
            icon,
            color: active ? Colors.white : AppColors.textMuted,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsStrip() {
    return Container(
      margin: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(border: Border(right: BorderSide.none)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.dashboard_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_banners.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Jami bannerlar',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: const BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.infoLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.visibility_rounded,
                      color: AppColors.info,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_activeBanners.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.info,
                        ),
                      ),
                      Text(
                        'Faol',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: const BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.visibility_off_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_inactiveBanners.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Faol emas',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(border: Border(right: BorderSide.none)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.event_busy_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_expiredBanners.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.error,
                        ),
                      ),
                      Text(
                        'Muddati tugagan',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Xatolik yuz berdi',
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadStaticBanners,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Qayta urinish'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(int crossAxisCount) {
    final filtered = _filteredBanners();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,

            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 16),
              child: Row(
                children: [
                  ...['Barchasi', 'Faol', 'Faol emas'].map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFilter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedFilter == f
                                  ? AppColors.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: _selectedFilter == f
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                color: _selectedFilter == f
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _selectedFilter == 'Barchasi'
                    ? 'Barcha bannerlar'
                    : '$_selectedFilter bannerlar',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '${filtered.length} ta',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (filtered.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 60),
                child: Text(
                  'Banner topilmadi',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                ),
              ),
            )
          else
            _viewMode == 'grid'
                ? SingleChildScrollView(
                  child: LayoutBuilder(
                      builder: (context, constraints) {
                        double totalSpacing = (crossAxisCount - 1) * 16;
                        double itemWidth =
                            (constraints.maxWidth - totalSpacing) /
                            crossAxisCount;
                        double dynamicHeight = (itemWidth / (20 / 9)) + 111;
                  
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: dynamicHeight,
                            //childAspectRatio: (20/9)
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final banner = filtered[index];
                            return _BannerGridCar(
                              banner: banner,
                              index: index,
                              isHovered: _hoveredIndex == index,
                              onHover: (v) =>
                                  setState(() => _hoveredIndex = v ? index : -1),
                              onEdit: () => _showEditBannerDialog(banner),
                              onDelete: () => _showDeleteDialog(banner.id ?? ''),
                              onPreview: () => _showPreviewDialog(banner),
                            );
                          },
                        );
                      },
                    ),
                )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final banner = filtered[index];
                      return _BannerListRow(
                        banner: banner,
                        isHovered: _hoveredIndex == index,
                        onHover: (v) =>
                            setState(() => _hoveredIndex = v ? index : -1),
                        onEdit: () => _showEditBannerDialog(banner),
                        onDelete: () => _showDeleteDialog(banner.id ?? ''),
                        onPreview: () => _showPreviewDialog(banner),
                      );
                    },
                  ),
        ],
      ),
    );
  }

  void _showAddBannerDialog() {
    showDialog(
      context: context,
      builder: (_) => BannerDialog(
        onSave: (newBanner) {
          // ✅ Faqat yangi element qo'shish
          setState(() => _banners.add(newBanner));
          _showSnack(
            'Banner qo\'shildi',
            AppColors.success,
            Icons.check_circle_rounded,
          );
        },
      ),
    );
  }

  void _showEditBannerDialog(BannerModel banner) {
    showDialog(
      context: context,
      builder: (_) => BannerDialog(
        banner: banner,
        onSave: (updatedBanner) {
          // ✅ Faqat o'sha elementni yangilash
          setState(() {
            final index = _banners.indexWhere((b) => b.id == updatedBanner.id);
            if (index != -1) _banners[index] = updatedBanner;
          });
          _showSnack(
            'Banner tahrirlandi',
            AppColors.sky,
            Icons.check_circle_rounded,
          );
        },
      ),
    );
  }

  void _showDeleteDialog(String bannerId) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 380,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,

            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bannerni o\'chirish',
                style: GoogleFonts.arvo(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bu amalni ortga qaytarib bo\'lmaydi. Bannerni o\'chirishni tasdiqlaysizmi?',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text(
                        'Bekor qilish',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _deleteBanner(bannerId);
                        Navigator.pop(dialogContext);
                        _showSnack(
                          'Banner o\'chirildi',
                          AppColors.slate500,
                          Icons.check_circle_rounded,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'O\'chirish',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPreviewDialog(BannerModel banner) {
    final isActive = banner.isActive ?? false;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.all(20),
        child: SizedBox(
          width: 660,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    // ✅ FIX: fixedImageUrl ishlatish
                    child: AspectRatio(
                      aspectRatio: 20 / 9,
                      child: Container(
                        width: double.infinity,
                        color: AppColors.surfaceLight,
                        child: const Icon(
                          Icons.image_not_supported_rounded,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.6),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isActive ? 'Faol' : 'Faol emas',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 20,
                    right: 20,
                    child: Text(
                      banner.title,
                      style: GoogleFonts.arvo(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                color: AppColors.success,
                                size: 13,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Tartib: ${banner.sortOrder}',
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                color: AppColors.warning,
                                size: 13,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Tugaydi: ${_safeDate(banner.expiresAt)}',
                                style: TextStyle(
                                  color: AppColors.warning,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: const Text('Yopish'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            backgroundColor: Colors.white,

                            side: const BorderSide(
                              color: Colors.grey,
                              width: 0.6,
                            ),
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditBannerDialog(banner);
                          },
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: const Text('Tahrirlash'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(String msg, Color color, IconData icon) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  BANNER GRID CARD
// ═══════════════════════════════════════════════════════════════
class _BannerGridCar extends StatelessWidget {
  final BannerModel banner;
  final int index;
  final bool isHovered;
  final void Function(bool) onHover;
  final VoidCallback onEdit, onDelete, onPreview;

  const _BannerGridCar({
    required this.banner,
    required this.index,
    required this.isHovered,
    required this.onHover,
    required this.onEdit,
    required this.onDelete,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = banner.isActive ?? false;
    final isExpired =
        DateTime.tryParse(banner.expiresAt)?.isBefore(DateTime.now()) ?? false;
    final Color statusColor = isExpired
        ? AppColors.error
        : (isActive ? AppColors.primary : AppColors.textDisabled);
    final String statusLabel = isExpired
        ? 'Muddati tugagan'
        : (isActive ? 'Faol' : 'Faol emas');
    final IconData statusIcon = isExpired
        ? Icons.event_busy_rounded
        : (isActive ? Icons.visibility_rounded : Icons.visibility_off_rounded);

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, isHovered ? -4.0 : 0.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHovered
                ? statusColor.withValues(alpha: 0.5)
                : (isActive
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.border),
            width: isHovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isHovered
                  ? statusColor.withValues(alpha: 0.15)
                  : AppColors.shadowLight,
              blurRadius: isHovered ? 24 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: AspectRatio(
                    aspectRatio: 20 / 9,
                    child: BannerImageWidget(imageUrl: banner.imageUrl ?? ''),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: Colors.white, size: 10),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.format_list_numbered_rounded,
                          color: Colors.white,
                          size: 10,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${banner.sortOrder}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    banner.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // ✅ FIX: _safeDate ishlatish
                  Text(
                    'Tugaydi: ${_safeDate(banner.expiresAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Spacer(),
                      _ActionBtn(
                        icon: Icons.remove_red_eye_rounded,
                        color: AppColors.info,
                        onTap: onPreview,
                      ),
                      const SizedBox(width: 6),
                      _ActionBtn(
                        icon: Icons.edit_rounded,
                        color: AppColors.primary,
                        onTap: onEdit,
                      ),
                      const SizedBox(width: 6),
                      _ActionBtn(
                        icon: Icons.delete_rounded,
                        color: AppColors.error,
                        onTap: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  BANNER LIST ROW
// ═══════════════════════════════════════════════════════════════
class _BannerListRow extends StatelessWidget {
  final BannerModel banner;
  final bool isHovered;
  final void Function(bool) onHover;
  final VoidCallback onEdit, onDelete, onPreview;

  const _BannerListRow({
    required this.banner,
    required this.isHovered,
    required this.onHover,
    required this.onEdit,
    required this.onDelete,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = banner.isActive ?? false;
    final isExpired =
        DateTime.tryParse(banner.expiresAt)?.isBefore(DateTime.now()) ?? false;
    final Color statusColor = isExpired
        ? AppColors.error
        : (isActive ? AppColors.primary : AppColors.textDisabled);
    final String statusLabel = isExpired
        ? 'Muddati tugagan'
        : (isActive ? 'Faol' : 'Faol emas');

    // ✅ FIX: imageUrl ni tuzatish

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isHovered ? AppColors.surfaceLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHovered
                ? statusColor.withValues(alpha: 0.4)
                : AppColors.border,
            width: isHovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isHovered
                  ? statusColor.withValues(alpha: 0.08)
                  : AppColors.shadowLight,
              blurRadius: isHovered ? 16 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  '${banner.sortOrder}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              // ✅ FIX: fixedImageUrl ishlatish
              child: Container(
                width: 80,
                height: 54,
                color: AppColors.surfaceLight,
                child: const Icon(
                  Icons.image_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    banner.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // ✅ FIX: _safeDate ishlatish
                  Text(
                    'Tugaydi: ${_safeDate(banner.expiresAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _ActionBtn(
              icon: Icons.remove_red_eye_rounded,
              color: AppColors.info,
              onTap: onPreview,
            ),
            const SizedBox(width: 6),
            _ActionBtn(
              icon: Icons.edit_rounded,
              color: AppColors.primary,
              onTap: onEdit,
            ),
            const SizedBox(width: 6),
            _ActionBtn(
              icon: Icons.delete_rounded,
              color: AppColors.error,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class BannerDialog extends StatefulWidget {
  final BannerModel? banner;
  final Function(BannerModel) onSave;

  const BannerDialog({super.key, this.banner, required this.onSave});

  @override
  State<BannerDialog> createState() => _BannerDialogState();
}

class _BannerDialogState extends State<BannerDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _orderCtrl;

  File? _pickedFile;
  Uint8List? _pickedBytes;

  DateTime? _expiresAt;
  bool _isActive = true;
  bool _isSaving = false;

  bool get _hasNewImage => kIsWeb ? _pickedBytes != null : _pickedFile != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.banner?.title ?? '');
    _orderCtrl = TextEditingController(
      text: widget.banner?.sortOrder.toString() ?? '1',
    );
    _isActive = widget.banner?.isActive ?? true; // null bo'lsa true
    debugPrint('🟢 initState: _isActive = $_isActive');
    if (widget.banner?.expiresAt != null) {
      _expiresAt = DateTime.tryParse(widget.banner!.expiresAt);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _orderCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (!mounted || picked == null) return;

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedBytes = bytes;
      });
    } else {
      setState(() => _pickedFile = File(picked.path));
    }
  }

  Widget _buildImagePreview() {
    if (kIsWeb && _pickedBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(_pickedBytes!, fit: BoxFit.cover),
          _changeOverlay(),
        ],
      );
    }
    if (!kIsWeb && _pickedFile != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.file(_pickedFile!, fit: BoxFit.cover),
          _changeOverlay(),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.add_photo_alternate_rounded,
            color: AppColors.primary,
            size: 34,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Rasm tanlash',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'JPG, PNG formatlar',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }

  Widget _changeOverlay() {
    return Positioned(
      bottom: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, color: Colors.white, size: 12),
            SizedBox(width: 4),
            Text(
              'O\'zgartirish',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      _showError('Sarlavha kiritish majburiy');
      return;
    }

    if (widget.banner == null && !_hasNewImage) {
      _showError('Rasm tanlang');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final bannerModel = BannerModel(
        id: widget.banner?.id ?? '',
        title: _titleCtrl.text.trim(),
        imageUrl: widget.banner?.imageUrl ?? '',
        sortOrder: int.tryParse(_orderCtrl.text) ?? 1,
        expiresAt: (_expiresAt ?? DateTime.now().add(const Duration(days: 30)))
            .toIso8601String(),
        isActive: _isActive, // Bu bool qiymat
      );

      final service = BannerService();
      BannerModel result;

      if (widget.banner == null) {
        // ✅ YANGI banner yaratish
        result = await service.createBanner(
          banner: bannerModel,
          image: kIsWeb ? null : _pickedFile,
          imageBytes: kIsWeb ? _pickedBytes : null,
          imageName: kIsWeb
              ? 'banner_${DateTime.now().millisecondsSinceEpoch}.jpg'
              : null,
        );
      } else {
        // ✅ Mavjud bannerni yangilash
        result = await service.updateBanner(
          id: widget.banner!.id.toString(),
          banner: bannerModel,
          image: kIsWeb ? null : _pickedFile,
          imageBytes: kIsWeb ? _pickedBytes : null,
          imageName: kIsWeb
              ? 'banner_${DateTime.now().millisecondsSinceEpoch}.jpg'
              : null,
        );
      }

      if (!mounted) return;
      widget.onSave(result);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
    prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.surfaceLight,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.banner != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: 560,
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_rounded : Icons.add_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit
                            ? 'Bannerni tahrirlash'
                            : 'Yangi banner qo\'shish',
                        style: GoogleFonts.arvo(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        isEdit
                            ? 'ID: ${widget.banner!.id}'
                            : 'Yangi banner yaratish',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _pickImage,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: AspectRatio(
                    aspectRatio: 20 / 9,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _hasNewImage
                              ? AppColors.primary
                              : AppColors.border,
                          width: _hasNewImage ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: _buildImagePreview(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleCtrl,
                decoration: _inputDeco('Sarlavha *', Icons.title_rounded),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _orderCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco(
                        'Tartib raqami',
                        Icons.format_list_numbered_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate:
                              _expiresAt ??
                              DateTime.now().add(const Duration(days: 30)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (!mounted) return;
                        if (d != null) setState(() => _expiresAt = d);
                      },
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _expiresAt != null
                                  ? '${_expiresAt!.year}-${_expiresAt!.month.toString().padLeft(2, '0')}-${_expiresAt!.day.toString().padLeft(2, '0')}'
                                  : 'Tugash sanasi',
                              style: TextStyle(
                                color: _expiresAt != null
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _isActive
                      ? AppColors.primaryLight
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isActive
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isActive
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: _isActive
                          ? AppColors.primary
                          : AppColors.textMuted,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isActive ? 'Faol' : 'Faol emas',
                      style: TextStyle(
                        color: _isActive
                            ? AppColors.primary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                      activeThumbColor: AppColors.primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.textSecondary,
                      ),
                      child: const Text(
                        'Bekor qilish',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isEdit ? Icons.save_rounded : Icons.add_rounded,
                              size: 18,
                            ),
                      label: Text(
                        isEdit ? 'Saqlash' : 'Qo\'shish',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: color, size: 15),
        ),
      ),
    );
  }
}

class BannerImageWidget extends StatefulWidget {
  final String imageUrl;

  const BannerImageWidget({super.key, required this.imageUrl});

  @override
  State<BannerImageWidget> createState() => _BannerImageWidgetState();
}

class _BannerImageWidgetState extends State<BannerImageWidget> {
  late Future<Uint8List?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = FileService.getImage(widget.imageUrl); // ✅ FileService
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _imageFuture, // ✅ setState bo'lsa ham qayta chaqirmaydi
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: AppColors.surfaceLight,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Container(
            color: AppColors.black,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.image_rounded,
                  color: AppColors.textMuted,
                  size: 36,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Rasm topilmadi',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                Text(
                  widget.imageUrl,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }

        return Image.memory(snapshot.data!, fit: BoxFit.cover);
      },
    );
  }
}

// ✅ STATUS ENUM
