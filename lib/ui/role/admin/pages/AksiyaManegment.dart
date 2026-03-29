import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhtasham_food/ui/role/admin/widget/ProfilIconWidget.dart';
import '../../../../const/colors/app_color.dart';
import '../models/promation_models.dart';
import '../service/file_service.dart';
import '../service/product_service.dart';
import '../service/promation_service.dart';
import 'dart:typed_data';

class AksiyaManagement extends StatefulWidget {
  const AksiyaManagement({super.key});

  @override
  State<AksiyaManagement> createState() => _AksiyaManagementState();
}

class _AksiyaManagementState extends State<AksiyaManagement> {
  final ProductService _productService = ProductService();

  List<Content> _promotions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPromotion();
  }

  Future<void> _loadPromotion() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final data = await PromotionService.getPromotions(page: 0, size: 100);
      if (!mounted) return;

      setState(() => _promotions = data.data?.contentList ?? []);
      debugPrint('✅ Yuklandi: ${_promotions.length} ta aksiya');
    } catch (e, stackTrace) {
      debugPrint('[PROMOTIONS ERROR] $e');
      debugPrint('StackTrace: $stackTrace');
      if (mounted) _showSnackbar('Aksiyalarni yuklashda xatolik: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: _isLoading
                ? const Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(),
              ),
            )
                : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aksiya',
                style: GoogleFonts.arvo(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _isLoading
                    ? 'Yuklanmoqda...'
                    : _promotions.isEmpty
                    ? 'Aksiya mavjud emas'
                    : 'Jami ${_promotions.length} ta aksiya',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _showPromotionDialog(),
              child: Container(
                padding: const EdgeInsets.only(top: 9, bottom: 9, left: 10, right: 14),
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
                    Icon(Icons.add_rounded, color: Colors.white, size: 19),
                    SizedBox(width: 6),
                    Text(
                      'Yangi aksiya',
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
          Container(width: 1, height: 30, color: AppColors.border),
          const SizedBox(width: 14),
          const ProfilIconWidget(),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_promotions.isEmpty) {
      return Center(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset("assets/icons/aksiya.png", width: 28, height: 30),
                ),
                const SizedBox(height: 12),
                Text(
                  "Aksiya mavjud emas",
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Yangi aksiya qo'shish uchun tugmani bosing",
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 220,
                  child: ElevatedButton.icon(
                    onPressed: _showPromotionDialog,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text(
                      "Aksiya qo'shish",
                      style: TextStyle(fontSize: 15, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPromotion,
      child: ListView.separated(
        padding: const EdgeInsets.all(28),
        itemCount: _promotions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final promo = _promotions[index];
          return _PromotionCard(
            promotion: promo,
            onEdit: () => _showPromotionDialog(promotion: promo),
            onDelete: () => _showDeleteDialog(promo),
            onBiriktirish: () => _showAssignProductsDialog(promotion: promo),
            onToggleStatus: () => _toggleStatus(promo),
          );
        },
      ),
    );
  }

  // ── Status toggle ──────────────────────────────────────────────────────────
  Future<void> _toggleStatus(Content promo) async {
    try {
      await PromotionService.toggleStatus(promo.id!, active: !(promo.active ?? false));
      await _loadPromotion();
      _showSnackbar((promo.active ?? false) ? 'Aksiya nofaol qilindi' : 'Aksiya faollashtirildi');
    } catch (e) {
      _showSnackbar('Xatolik: $e', isError: true);
    }
  }

  // ── Aksiya qo'shish / tahrirlash dialogi ──────────────────────────────────
  void _showPromotionDialog({Content? promotion}) {
    final isEdit = promotion != null;
    final titleCtrl = TextEditingController(text: promotion?.title ?? '');

    // Chegirma turi: 'percentage' yoki 'fixed'
    String discountType = 'percentage';
    final percentageCtrl = TextEditingController();
    final fixedAmountCtrl = TextEditingController();

    // Vaqtlar
    DateTime? startDate = promotion?.startDate != null
        ? DateTime.tryParse(promotion!.startDate!)
        : null;
    DateTime? endDate = promotion?.endDate != null
        ? DateTime.tryParse(promotion!.endDate!)
        : null;

    // Agar tahrirlash bo'lsa, mavjud ma'lumotlarni to'ldirish
    if (isEdit) {
      if ((promotion.discountPercentage ?? 0) > 0) {
        discountType = 'percentage';
        percentageCtrl.text = (promotion.discountPercentage ?? 0).toString();
      } else if ((promotion.fixedDiscountAmount ?? 0) > 0) {
        discountType = 'fixed';
        fixedAmountCtrl.text = (promotion.fixedDiscountAmount ?? 0).toString();
      }
    }

    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(24),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.success, AppColors.primaryDark],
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEdit ? 'Aksiyani tahrirlash' : 'Yangi aksiya',
                              style: GoogleFonts.arvo(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              isEdit ? 'ID: ${promotion?.id ?? ''}' : 'Yangi aksiya yarating',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border, width: 0.8),
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Aksiya nomi
                  TextField(
                    controller: titleCtrl,
                    decoration: _fieldDeco('Aksiya nomi *', Icons.local_offer_rounded),
                  ),
                  const SizedBox(height: 16),

                  // Chegirma turi dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chegirma turi *',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: discountType,
                              isExpanded: true,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
                              iconSize: 24,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  discountType = value!;
                                });
                              },
                              items: const [
                                DropdownMenuItem(
                                  value: 'percentage',
                                  child: Row(
                                    children: [
                                      Icon(Icons.percent_rounded, size: 18, color: AppColors.primary),
                                      SizedBox(width: 8),
                                      Text('Foizli chegirma (%)'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'fixed',
                                  child: Row(
                                    children: [
                                      Icon(Icons.money_rounded, size: 18, color: AppColors.primary),
                                      SizedBox(width: 8),
                                      Text('Qattiq chegirma (so\'m)'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Chegirma qiymati (dinamik)
                  if (discountType == 'percentage')
                    TextField(
                      controller: percentageCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: _fieldDeco('Chegirma foizi (%) *', Icons.percent_rounded),
                    )
                  else
                    TextField(
                      controller: fixedAmountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: _fieldDeco('Chegirma summasi (so\'m) *', Icons.money_rounded),
                    ),
                  const SizedBox(height: 16),

                  // Boshlanish vaqti
                  _buildDateTimePicker(
                    label: 'Boshlanish vaqti',
                    icon: Icons.play_arrow_rounded,
                    dateTime: startDate,
                    onChanged: (dt) => setState(() => startDate = dt),
                  ),
                  const SizedBox(height: 12),

                  // Tugash vaqti
                  _buildDateTimePicker(
                    label: 'Tugash vaqti',
                    icon: Icons.stop_rounded,
                    dateTime: endDate,
                    onChanged: (dt) => setState(() => endDate = dt),
                  ),
                  const SizedBox(height: 24),

                  // Tugmalar
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isSaving ? null : () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: const BorderSide(color: AppColors.border),
                            foregroundColor: AppColors.textSecondary,
                          ),
                          child: const Text('Bekor qilish', style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isSaving
                              ? null
                              : () async {
                            final title = titleCtrl.text.trim();

                            if (title.isEmpty) {
                              _showSnackbar('Aksiya nomini kiriting', isError: true);
                              return;
                            }

                            double? discountPercentage;
                            double? fixedDiscountAmount;

                            if (discountType == 'percentage') {
                              discountPercentage = double.tryParse(percentageCtrl.text.trim());
                              if (discountPercentage == null || discountPercentage <= 0) {
                                _showSnackbar('Chegirma foizi 0 dan katta bo\'lishi shart',
                                    isError: true);
                                return;
                              }
                              fixedDiscountAmount = 0;
                            } else {
                              fixedDiscountAmount = double.tryParse(fixedAmountCtrl.text.trim());
                              if (fixedDiscountAmount == null || fixedDiscountAmount <= 0) {
                                _showSnackbar('Chegirma summasi 0 dan katta bo\'lishi shart',
                                    isError: true);
                                return;
                              }
                              discountPercentage = 0;
                            }

                            // Sanalarni formatlash (LocalDateTime formatida)
                            String? startDateStr;
                            String? endDateStr;

                            if (startDate != null) {
                              startDateStr = _formatDateTimeForBackend(startDate!);
                            }
                            if (endDate != null) {
                              endDateStr = _formatDateTimeForBackend(endDate!);
                            }

                            setState(() => isSaving = true);
                            try {
                              if (isEdit) {
                                await PromotionService.updatePromotion(
                                  promotion!.id!,
                                  title: title,
                                  discountPercentage: discountPercentage,
                                  fixedDiscountAmount: fixedDiscountAmount,
                                  startDate: startDateStr,
                                  endDate: endDateStr,
                                );
                              } else {
                                await PromotionService.createPromotion(
                                  title: title,
                                  discountPercentage: discountPercentage,
                                  fixedDiscountAmount: fixedDiscountAmount,
                                  startDate: startDateStr,
                                  endDate: endDateStr,
                                );
                              }
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              await _loadPromotion();
                              _showSnackbar(isEdit ? 'Aksiya yangilandi' : "Aksiya qo'shildi");
                            } catch (e) {
                              if (!ctx.mounted) return;
                              _showSnackbar(e.toString().replaceAll('Exception: ', ''),
                                  isError: true);
                            } finally {
                              setState(() => isSaving = false);
                            }
                          },
                          icon: isSaving
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                              : Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 18),
                          label: Text(isEdit ? 'Saqlash' : "Qo'shish",
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        ),
      ),
    );
  }

  // Backend uchun sana formatlash (yyyy-MM-ddTHH:mm:ss)
  String _formatDateTimeForBackend(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');

    return '$year-$month-${day}T$hour:$minute:$second';
  }

  // Vaqt tanlash widgeti
  Widget _buildDateTimePicker({
    required String label,
    required IconData icon,
    required DateTime? dateTime,
    required Function(DateTime?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: dateTime ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AppColors.primary,
                        onPrimary: Colors.white,
                        surface: Colors.white,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(dateTime ?? DateTime.now()),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.primary,
                          onPrimary: Colors.white,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (time != null) {
                  final newDateTime = DateTime(
                    picked.year,
                    picked.month,
                    picked.day,
                    time.hour,
                    time.minute,
                  );
                  onChanged(newDateTime);
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      dateTime != null
                          ? '${dateTime.year}-${_twoDigits(dateTime.month)}-${_twoDigits(dateTime.day)} ${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}'
                          : 'Tanlanmagan',
                      style: TextStyle(
                        fontSize: 14,
                        color: dateTime != null ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  // ── O'chirish dialogi ─────────────────────────────────────────────────────
  void _showDeleteDialog(Content promotion) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 360,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.errorBg, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.delete_outline_rounded, color: AppColors.red, size: 32),
              ),
              const SizedBox(height: 16),
              Text("Aksiyani o'chirish",
                  style: GoogleFonts.arvo(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                '"${promotion.title}" aksiyasini o\'chirmoqchimisiz?',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('Bekor qilish',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        setState(() => _isLoading = true);
                        try {
                          await PromotionService.deletePromotion(promotion.id.toString());
                          await _loadPromotion();
                          _showSnackbar("Aksiya o'chirildi");
                        } catch (e) {
                          _showSnackbar('Xatolik: $e', isError: true);
                        } finally {
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("O'chirish", style: TextStyle(fontWeight: FontWeight.w700)),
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

  // ── Mahsulot biriktirish dialogi ──────────────────────────────────────────
  void _showAssignProductsDialog({required Content promotion}) {
    String selectedFilterCategory = 'Barchasi';
    final Set<String> selectedIds = {};
    final List<Map<String, dynamic>> _allProducts = [];
    bool _productsLoading = false;
    bool _productsError = false;
    List<String> _filterCats = ['Barchasi'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          Future<void> loadProducts() async {
            setState(() {
              _productsLoading = true;
              _productsError = false;
            });
            try {
              final response = await _productService.getAllProducts(
                page: 0,
                size: 200,
                sortBy: 'createdAt',
                sortOrder: 'desc',
              );
              if (!ctx.mounted) return;
              if (response.success == true) {
                final list = response.data?.contentList ?? [];
                final mapped = <Map<String, dynamic>>[];
                final catSet = <String>{};
                for (final product in list) {
                  try {
                    // Cast qilishdan oldin tipni tekshir
                    if (product is! Map<String, dynamic>) {
                      debugPrint('Skip: product is ${product.runtimeType}');
                      continue; // Map emas bo'lsa o'tkazib yubor
                    }
                    //TODO
                    final p = product as Map<String, dynamic>;
                    // ... qolgan kod
                    final cats = p['categories'] as List?;
                    final firstCat = (cats != null && cats.isNotEmpty)
                        ? cats.first as Map<String, dynamic>
                        : null;
                    final catName = firstCat?['name']?.toString() ?? '';
                    final price = (p['price'] ?? 0).toDouble();
                    final currentPrice = (p['currentPrice'] ?? price).toDouble();
                    final hasDiscount = currentPrice < price;
                    final imageUrl = p['imageUrl']?.toString();

                    if (catName.isNotEmpty) catSet.add(catName);

                    mapped.add({
                      'id': p['id']?.toString() ?? '',
                      'nomi': p['name'] ?? '',
                      'narxi': price,
                      'chegirma_narxi': hasDiscount ? currentPrice : null,
                      'kategoriya_nomi': catName,
                      'holati': p['isAvailable'] ?? true,
                      'rasmlar': imageUrl != null ? [imageUrl] : [],
                    });
                  } catch (e) {
                    debugPrint('Mapping error: $e');
                  }
                }

                setState(() {
                  _allProducts.clear();
                  _allProducts.addAll(mapped);
                  _filterCats = ['Barchasi', ...catSet.toList()];
                  _productsLoading = false;
                });
              } else {
                setState(() {
                  _productsLoading = false;
                  _productsError = true;
                });
              }
            } catch (e) {
              debugPrint('[PRODUCTS DIALOG ERROR] $e');
              if (ctx.mounted) {
                setState(() {
                  _productsLoading = false;
                  _productsError = true;
                });
              }
            }
          }

          if (_allProducts.isEmpty && !_productsLoading && !_productsError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (ctx.mounted) loadProducts();
            });
          }

          final filtered = selectedFilterCategory == 'Barchasi'
              ? _allProducts
              : _allProducts.where((p) => p['kategoriya_nomi'] == selectedFilterCategory).toList();

          final crossAxisCount = MediaQuery.of(context).size.width > 1100 ? 4 : 3;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              width: 1000,
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.90),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 16, 16, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: AppColors.border)),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                              color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.local_offer_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${promotion.title} — mahsulotlarni tanlang',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                "Aksiyaga biriktirmoqchi bo'lgan mahsulotlarni belgilang",
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded, size: 18, color: Colors.black),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: const BorderSide(color: AppColors.border, width: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Kategoriya filtri
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: AppColors.border, width: 0.6)),
                    ),
                    child: SizedBox(
                      height: 36,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filterCats.length,
                        itemBuilder: (_, i) {
                          final c = _filterCats[i];
                          final active = selectedFilterCategory == c;
                          return GestureDetector(
                            onTap: () => setState(() => selectedFilterCategory = c),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: active ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(40),
                                border: Border.all(
                                  color: active ? AppColors.primary : Colors.grey.shade200,
                                  width: 1.2,
                                ),
                                boxShadow: active
                                    ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                                    : [],
                              ),
                              child: Text(
                                c,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: active ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Grid
                  Expanded(
                    child: _productsLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _productsError
                        ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_rounded,
                              size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 10),
                          const Text('Mahsulotlarni yuklab bo\'lmadi',
                              style: TextStyle(color: AppColors.textMuted)),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => loadProducts(),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Qayta urinish'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    )
                        : filtered.isEmpty
                        ? const Center(
                      child: Text('Mahsulot topilmadi',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                    )
                        : Scrollbar(
                      thumbVisibility: true,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(20),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.80,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final p = filtered[index];
                          final id = p['id'] as String;
                          final selected = selectedIds.contains(id);
                          final imageUrl = (p['rasmlar'] as List?)?.isNotEmpty == true
                              ? p['rasmlar'][0].toString()
                              : null;
                          final double narx = (p['narxi'] ?? 0).toDouble();
                          final double? chegirma = p['chegirma_narxi'] != null
                              ? (p['chegirma_narxi'] as num).toDouble()
                              : null;
                          final bool mavjud = p['holati'] == true;

                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => setState(() {
                                if (selectedIds.contains(id)) {
                                  selectedIds.remove(id);
                                } else {
                                  selectedIds.add(id);
                                }
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected ? AppColors.primary : AppColors.border,
                                    width: selected ? 2.0 : 1.0,
                                  ),
                                  boxShadow: selected
                                      ? [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.15),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                      : [],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ClipRRect(
                                            borderRadius: const BorderRadius.vertical(
                                                top: Radius.circular(13)),
                                            child: selected
                                                ? ColorFiltered(
                                              colorFilter: ColorFilter.mode(
                                                  Colors.white
                                                      .withValues(alpha: 0.5),
                                                  BlendMode.lighten),
                                              child: imageUrl != null
                                                  ? _NetworkImageWithAuth(
                                                  imageUrl: imageUrl)
                                                  : _buildPlaceholder(),
                                            )
                                                : (imageUrl != null
                                                ? _NetworkImageWithAuth(
                                                imageUrl: imageUrl)
                                                : _buildPlaceholder()),
                                          ),
                                          if (!mavjud)
                                            Positioned(
                                              top: 6,
                                              left: 6,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.black54,
                                                  borderRadius:
                                                  BorderRadius.circular(20),
                                                ),
                                                child: const Text(
                                                  'Mavjud emas',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.w600),
                                                ),
                                              ),
                                            ),
                                          if (chegirma != null)
                                            Positioned(
                                              top: mavjud ? 6 : 26,
                                              left: 6,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.red,
                                                  borderRadius:
                                                  BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  '-${((narx - chegirma) / narx * 100).round()}%',
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight: FontWeight.w700),
                                                ),
                                              ),
                                            ),
                                          Positioned(
                                            bottom: 7,
                                            right: 7,
                                            child: AnimatedContainer(
                                              duration:
                                              const Duration(milliseconds: 180),
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? AppColors.primary
                                                    : Colors.white,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: selected
                                                      ? AppColors.primary
                                                      : AppColors.border,
                                                  width: 1.5,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.1),
                                                    blurRadius: 4,
                                                  ),
                                                ],
                                              ),
                                              child: selected
                                                  ? const Icon(Icons.check_rounded,
                                                  color: Colors.white, size: 14)
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p['nomi'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 3),
                                          if (chegirma != null)
                                            Text(
                                              "${narx.toStringAsFixed(0)} so'm",
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: AppColors.textMuted,
                                                decoration: TextDecoration.lineThrough,
                                              ),
                                            ),
                                          Text(
                                            "${(chegirma ?? narx).toStringAsFixed(0)} so'm",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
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
                  ),

                  // Footer
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppColors.border)),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_rounded, size: 14, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Tanlangan: ${selectedIds.length} ta',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            side: const BorderSide(color: AppColors.border),
                            foregroundColor: AppColors.textSecondary,
                          ),
                          child: const Text('Bekor qilish',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: selectedIds.isEmpty
                              ? null
                              : () async {
                            Navigator.pop(ctx);
                            try {
                              await PromotionService.assignProducts(
                                promotion.id.toString(),
                                selectedIds.toList(),
                              );
                              _showSnackbar(
                                  "${selectedIds.length} ta mahsulot '${promotion.title}' aksiyasiga biriktirildi");
                            } catch (e) {
                              _showSnackbar('Biriktrishda xatolik: $e', isError: true);
                            }
                          },
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: Text(
                            selectedIds.isEmpty
                                ? "Mahsulot tanlang"
                                : "${selectedIds.length} ta mahsulot biriktirish",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.border,
                            disabledForegroundColor: AppColors.textMuted,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _buildPlaceholder() => Container(
    color: AppColors.slate100,
    child: const Center(
      child: Icon(Icons.image_not_supported_rounded, color: AppColors.textMuted, size: 28),
    ),
  );

  void _showSnackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isError ? AppColors.red : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static InputDecoration _fieldDeco(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
    prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.slate50,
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
      borderSide: const BorderSide(color: AppColors.success, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

// ── Network image with auth ────────────────────────────────────────────────
class _NetworkImageWithAuth extends StatefulWidget {
  final String imageUrl;
  const _NetworkImageWithAuth({required this.imageUrl});

  @override
  State<_NetworkImageWithAuth> createState() => _NetworkImageWithAuthState();
}

class _NetworkImageWithAuthState extends State<_NetworkImageWithAuth> {
  late Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = FileService.getImage(widget.imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Container(
            color: AppColors.slate200,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          );
        }
        if (snap.hasData && snap.data != null) {
          return Image.memory(snap.data!,
              fit: BoxFit.cover, width: double.infinity, height: double.infinity);
        }
        return Container(
          color: AppColors.slate100,
          child: const Icon(Icons.broken_image_rounded, color: AppColors.textMuted, size: 32),
        );
      },
    );
  }
}

// ── Promotion Card ─────────────────────────────────────────────────────────
class _PromotionCard extends StatefulWidget {
  final Content promotion;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onBiriktirish;
  final VoidCallback onToggleStatus;

  const _PromotionCard({
    required this.promotion,
    required this.onEdit,
    required this.onDelete,
    required this.onBiriktirish,
    required this.onToggleStatus,
  });

  @override
  State<_PromotionCard> createState() => _PromotionCardState();
}

class _PromotionCardState extends State<_PromotionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final promo = widget.promotion;

    // Chegirma matnini aniqlash (null safety qo'shildi)
    String discountText;
    IconData discountIcon;
    final discountPercentage = promo.discountPercentage ?? 0;
    final fixedDiscountAmount = promo.fixedDiscountAmount ?? 0;

    if (discountPercentage > 0) {
      discountText = '-${discountPercentage.toStringAsFixed(0)}%';
      discountIcon = Icons.percent_rounded;
    } else if (fixedDiscountAmount > 0) {
      discountText = '-${fixedDiscountAmount.toStringAsFixed(0)}';
      discountIcon = Icons.money_rounded;
    } else {
      discountText = '0%';
      discountIcon = Icons.percent_rounded;
    }

    // Vaqtni formatlash
    String dateText = '';
    if (promo.startDate != null && promo.endDate != null) {
      try {
        final start = DateTime.parse(promo.startDate!);
        final end = DateTime.parse(promo.endDate!);
        dateText = '${start.day}.${start.month} - ${end.day}.${end.month}.${end.year}';
      } catch (e) {
        dateText = '${promo.startDate} - ${promo.endDate}';
      }
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -2.0 : 0.0),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered ? AppColors.success.withValues(alpha: 0.5) : AppColors.border,
            width: _isHovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? AppColors.success.withValues(alpha: 0.1) : AppColors.shadowLight,
              blurRadius: _isHovered ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Chegirma badge
            Container(
              width: 70,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(discountIcon, size: 14, color: AppColors.primary),
                    const SizedBox(height: 2),
                    Text(
                      discountText,
                      style: TextStyle(
                        fontSize: fixedDiscountAmount > 0 ? 10 : 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Aksiya icon
            SizedBox(
              width: 42,
              height: 42,
              child: Image.asset("assets/icons/aksiya.png", width: 30, height: 30),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          promo.title ?? '',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (promo.active ?? false)
                              ? AppColors.success.withValues(alpha: 0.1)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: (promo.active ?? false)
                                ? AppColors.success.withValues(alpha: 0.3)
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          (promo.active ?? false) ? 'Aktiv' : 'Nofaol',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: (promo.active ?? false) ? AppColors.success : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${(promo.id ?? '').length > 8 ? '${(promo.id ?? '').substring(0, 8)}...' : (promo.id ?? '')}'
                        '${dateText.isNotEmpty ? "  •  $dateText" : ""}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Amallar
            Row(
              children: [
                _ActionBtn(
                  icon: Icons.add_circle_outline_rounded,
                  color: AppColors.primary,
                  label: 'Biriktirish',
                  onTap: widget.onBiriktirish,
                ),

                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.edit_rounded,
                  color: AppColors.sky,
                  label: 'Tahrirlash',
                  onTap: widget.onEdit,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.delete_rounded,
                  color: AppColors.red,
                  label: "O'chirish",
                  onTap: widget.onDelete,
                ),
                const SizedBox(width: 12),

                GestureDetector(
          onTap: widget.onToggleStatus,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: 60,
            height: 35,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              // Rasmga qarab ranglar o'zgarishi
              color: promo.active ?? false ? Color(0xFF90E4B1) : Color(0xFFEBE4EF),
              border: Border.all(
                color: promo.active ?? false ? Colors.transparent : Color(0xFFA299A8),
                width: 2,
              ),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              // Holatga qarab aylanani chapga yoki o'ngga surish
              alignment: promo.active ?? false ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Ichki aylana rangi
                    color: promo.active ?? false ? Color(0xFF1DB954) : Color(0xFF7F7883),
                  ),
                ),
              ),
            ),
          ),
        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action Button ──────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}