import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:muhtasham_food/ui/role/admin/widget/ProfilIconWidget.dart';
import '../../../../const/colors/app_color.dart';
import '../models/category_model.dart';
import '../service/category_service.dart';

// ─────────────────────────────────────────────
// CategoryManagement – faqat kategoriyalarni boshqarish
// ─────────────────────────────────────────────
class CategoryManagement extends StatefulWidget {
  const CategoryManagement({super.key});

  @override
  State<CategoryManagement> createState() => _CategoryManagementState();
}

class _CategoryManagementState extends State<CategoryManagement> {
  late final CategoryService _categoryService;

  List<CategoryItem> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _categoryService = CategoryService();
    _loadCategories();
  }

  @override
  void dispose() {
    _categoryService.dispose();
    super.dispose();
  }

  // ── Kategoriyalarni yuklash ────────────────
  Future<void> _loadCategories() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final data = await _categoryService.getAllCategories();
      if (!mounted) return;
      setState(() => _categories = data);
    } catch (e) {
      debugPrint('[CATEGORIES ERROR] $e');
      if (mounted) {
        _showSnackbar('Kategoriya yuklashda xatolik: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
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
                : _buildContent(),
          ),
        ],
      ),
    );
  }

  // ── Top bar ───────────────────────────────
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
                'Kategoriya',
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
              else if (_categories.isEmpty)
                Text(
                  'Kategoriya mavjud emas',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                Text(
                  'Jami ${_categories.length} ta kategoriya',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const Spacer(),
          // Yangi kategoriya
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _showCategoryAddDialog(),
              child: Container(
                padding: const EdgeInsets.only(
                  top: 9,
                  bottom: 9,
                  left: 10,
                  right: 14,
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
                    Icon(Icons.add_rounded, color: Colors.white, size: 19),
                    SizedBox(width: 6),
                    Text(
                      'Yangi kategoriya',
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

  // ── Asosiy kontent ────────────────────────
  Widget _buildContent() {
    if (_categories.isEmpty) {
      return Expanded(
        child: Center(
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
                    "Kategoriya mavjud emas",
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
                      onPressed: _showCategoryAddDialog,
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text(
                        "Kategoriya qo'shish",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        // Primary rang
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14, // Vertikal paddingni oshirdim
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        minimumSize: const Size(
                          double.infinity,
                          48,
                        ), // Minimal balandlik
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCategories,
      child: ListView.separated(
        padding: const EdgeInsets.all(28),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return _CategoryCard(
            category: cat,
            onEdit: () => _showCategoryAddDialog(category: cat),
            onDelete: () => _showCategoryDeleteDialog(cat),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────
  // Snackbar
  // ─────────────────────────────────────────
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

  // ─────────────────────────────────────────
  // Kategoriya qo'shish / tahrirlash dialog
  // ─────────────────────────────────────────
  void _showCategoryAddDialog({CategoryItem? category}) {
    final nameCtrl = TextEditingController(text: category?.name ?? '');
    final orderCtrl = TextEditingController(
      text: category?.sortOrder?.toString() ?? '1',
    );
    File? pickedFile;
    Uint8List? pickedBytes;
    bool isSaving = false;
    final isEdit = category != null;

    Future<void> pickImage(StateSetter setS) async {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked == null) return;
      if (kIsWeb) {
        pickedBytes = await picked.readAsBytes();
      } else {
        pickedFile = File(picked.path);
      }
      setS(() {});
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final hasImage = kIsWeb ? pickedBytes != null : pickedFile != null;

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            insetPadding: const EdgeInsets.all(20),
            child: Container(
              width: 420,
              padding: const EdgeInsets.all(28),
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
                            gradient: LinearGradient(
                              colors: [
                                AppColors.success,
                                AppColors.primaryDark,
                              ],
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
                                isEdit
                                    ? 'Kategoriyani tahrirlash'
                                    : 'Yangi kategoriya',
                                style: GoogleFonts.arvo(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                isEdit
                                    ? 'ID: ${category.id}'
                                    : "Yangi kategoriya qo'shish",
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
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
                    // Rasm
                    GestureDetector(
                      onTap: () => pickImage(setS),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasImage
                                  ? AppColors.success
                                  : AppColors.border,
                              width: hasImage ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: hasImage
                                ? (kIsWeb
                                      ? Image.memory(
                                          pickedBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          pickedFile!,
                                          fit: BoxFit.cover,
                                        ))
                                : const Icon(
                                    Icons.add_photo_alternate_rounded,
                                    color: AppColors.textMuted,
                                    size: 40,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Nom
                    TextField(
                      controller: nameCtrl,
                      decoration: _fieldDeco(
                        'Kategoriya nomi *',
                        Icons.category_rounded,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Tartib
                    TextField(
                      controller: orderCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDeco(
                        'Tartib raqami',
                        Icons.format_list_numbered_rounded,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Tugmalar
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSaving
                                ? null
                                : () => Navigator.pop(ctx),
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
                            onPressed: isSaving
                                ? null
                                : () async {
                                    if (nameCtrl.text.trim().isEmpty) {
                                      _showSnackbar(
                                        'Kategoriya nomini kiriting',
                                      );
                                      return;
                                    }
                                    setS(() => isSaving = true);
                                    try {
                                      final model = CategoryItem(
                                        id: category?.id,
                                        name: nameCtrl.text.trim(),
                                        sortOrder:
                                            int.tryParse(orderCtrl.text) ?? 1,
                                      );
                                      if (isEdit) {
                                        await _categoryService.updateCategory(
                                          category: model,
                                          image: kIsWeb ? null : pickedFile,
                                          imageBytes: kIsWeb
                                              ? pickedBytes
                                              : null,
                                        );
                                      } else {
                                        await _categoryService.createCategory(
                                          category: model,
                                          image: kIsWeb ? null : pickedFile,
                                          imageBytes: kIsWeb
                                              ? pickedBytes
                                              : null,
                                        );
                                      }
                                      if (!ctx.mounted) return;
                                      Navigator.pop(ctx);
                                      await _loadCategories();
                                      _showSnackbar(
                                        isEdit
                                            ? 'Kategoriya yangilandi'
                                            : "Kategoriya qo'shildi",
                                      );
                                    } catch (e) {
                                      if (!ctx.mounted) return;
                                      _showSnackbar(
                                        e.toString().replaceAll(
                                          'Exception: ',
                                          '',
                                        ),
                                        isError: true,
                                      );
                                    } finally {
                                      setS(() => isSaving = false);
                                    }
                                  },
                            icon: isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    isEdit
                                        ? Icons.save_rounded
                                        : Icons.add_rounded,
                                    size: 18,
                                  ),
                            label: Text(
                              isEdit ? 'Saqlash' : "Qo'shish",
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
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
        },
      ),
    );
  }

  void _showCategoryDeleteDialog(CategoryItem category) {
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
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.red,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Kategoriyani o'chirish",
                style: GoogleFonts.arvo(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Siz "${category.name}" kategoriyasini o\'chirmoqchimisiz?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppColors.border),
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
                      onPressed: () async {
                        Navigator.pop(context);
                        setState(() => _isLoading = true);
                        try {
                          await _categoryService.deleteCategory(category.id!);
                          await _loadCategories();
                          _showSnackbar("Kategoriya o'chirildi");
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "O'chirish",
                        style: TextStyle(fontWeight: FontWeight.w700),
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

  static InputDecoration _fieldDeco(String label, IconData icon) =>
      InputDecoration(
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      );
}

// ─────────────────────────────────────────────
// _CategoryCard – har bir kategoriya kartasi
// ─────────────────────────────────────────────
class _CategoryCard extends StatefulWidget {
  final CategoryItem category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    print(
      "https://wai-nonappropriable-hamza.ngrok-free.dev/api/v1/files/display?path=${widget.category.imageUrl}",
    );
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
            color: _isHovered
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.border,
            width: _isHovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.shadowLight,
              blurRadius: _isHovered ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Tartib raqami
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success.withValues(alpha: 0.15),
                    AppColors.success.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  '${widget.category.sortOrder ?? 1}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Kategoriya ikonkasi
            GestureDetector(
              onTap: () {
                setState(() {
                  print("bu xato ekan ${widget.category.imageUrl}");
                });
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: widget.category.imageUrl != null
                    ? CachedNetworkImage(
                  imageUrl: "https://wai-nonappropriable-hamza.ngrok-free.dev/api/v1/files/display?path=${widget.category.imageUrl}",
                  httpHeaders: {
                    "ngrok-skip-browser-warning": "true", // Ngrok ogohlantirishini o'chiradi
                  },
                  placeholder: (context, url) => const CircularProgressIndicator(),
                  errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                )
                    : const Icon(
                        Icons.add_photo_alternate_rounded,
                        color: AppColors.textMuted,
                        size: 40,
                      ),
              ),
            ),
            const SizedBox(width: 14),
            // Kategoriya ma'lumotlari
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.category.name ?? '',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        'ID: ${widget.category.id}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        "https://wai-nonappropriable-hamza.ngrok-free.dev/api/v1/files/display?path=${widget.category.imageUrl}",
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Amallar
            Row(
              children: [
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
                SizedBox(width: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Kichik amal tugmasi
// ─────────────────────────────────────────────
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
