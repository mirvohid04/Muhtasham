import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart' as dio;
import 'package:image_picker/image_picker.dart';
import 'package:muhtasham_food/ui/role/admin/widget/ProfilIconWidget.dart';
import '../../../../const/colors/app_color.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../service/category_service.dart';
import '../service/file_service.dart';
import '../service/product_service.dart';

// ─────────────────────────────────────────────
// Yordamchi: tarmoq holatini tekshirish
// ─────────────────────────────────────────────
Future<bool> _hasInternet() async {
  try {
    final result = await InternetAddress.lookup('google.com')
        .timeout(const Duration(seconds: 5));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

// ─────────────────────────────────────────────
// MenuManagement – faqat mahsulotlarni boshqarish
// ─────────────────────────────────────────────
class MenuManagement extends StatefulWidget {
  const MenuManagement({super.key});

  @override
  State<MenuManagement> createState() => _MenuManagementState();
}

class _MenuManagementState extends State<MenuManagement>
    with TickerProviderStateMixin {
  late final CategoryService _categoryService;
  final _productService = ProductService();

  int _hoveredIndex = -1;
  String _selectedCategory = 'Barchasi';
  String _searchQuery = '';
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  final TextEditingController _searchController = TextEditingController();

  List<CategoryItem> _categories = [];
  bool _categoriesLoading = false;

  final Map<String, Map<String, dynamic>> _productsMap = {};
  List<String> _productOrder = [];
  bool _isLoading = false;
  bool _isServerError = false;
  bool _isNoInternet = false;
  int _currentPage = 0;
  final int _pageSize = 10;
  int _totalElements = 0;
  int _totalPages = 0;

  List<Map<String, dynamic>> get _filteredTaomlar =>
      _productOrder.map((id) => _productsMap[id]!).toList();

  @override
  void initState() {
    super.initState();
    _categoryService = CategoryService();

    _searchController.addListener(() {
      final q = _searchController.text;
      if (q == _searchQuery) return;
      setState(() => _searchQuery = q);
      _currentPage = 0;
      _loadProducts();
    });

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _loadCategories();
  }

  @override
  void dispose() {
    _categoryService.dispose();
    _searchController.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Kategoriyalarni yuklash (faqat filter uchun) ──
  Future<void> _loadCategories() async {
    if (_categoriesLoading) return;
    setState(() => _categoriesLoading = true);
    try {
      final data = await _categoryService.getAllCategories();
      if (!mounted) return;
      setState(() {
        _categories = [
          CategoryItem(id: '0', name: 'Barchasi', sortOrder: -1),
          ...data,
        ];
      });
      _loadProducts();
    } catch (e) {
      debugPrint('[CATEGORIES ERROR] $e');
      if (mounted) _showSnackbar('Kategoriya yuklashda xatolik: $e', isError: true);
    } finally {
      if (mounted) setState(() => _categoriesLoading = false);
    }
  }

  // ── Mahsulotlarni yuklash ─────────────────
  Future<void> _loadProducts() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _isServerError = false;
      _isNoInternet = false;
    });

    try {
      String? categoryId;
      if (_selectedCategory != 'Barchasi') {
        final cat = _categories.firstWhere(
              (c) => c.name == _selectedCategory,
          orElse: () => CategoryItem(id: '', name: ''),
        );
        categoryId = (cat.id != '' && cat.id != '0') ? cat.id : null;
      }

      final response = await _productService.getAllProducts(
        page: _currentPage,
        size: _pageSize,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        categoryId: categoryId,
        sortBy: 'createdAt',
        sortOrder: 'desc',
      );

      if (!mounted) return;

      if (response.success == true) {
        final list = response.data?.contentList ?? [];
        final mapped = _mapProductsToMap(list);
        setState(() {
          _productsMap.clear();
          _productOrder.clear();
          for (final p in mapped) {
            final id = p['id'] as String;
            _productsMap[id] = p;
            _productOrder.add(id);
          }
          _totalElements = response.data?.page?.totalElements?.toInt() ?? 0;
          _totalPages = response.data?.page?.totalPages?.toInt() ?? 0;
        });
      } else {
        setState(() => _isServerError = true);
      }
    } on SocketException {
      if (mounted) setState(() => _isNoInternet = true);
    } catch (e) {
      debugPrint('[PRODUCTS ERROR] $e');
      if (mounted) {
        final hasNet = await _hasInternet();
        setState(() {
          if (!hasNet) {
            _isNoInternet = true;
          } else {
            _isServerError = true;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Mapping ───────────────────────────────
  List<Map<String, dynamic>> _mapProductsToMap(List<dynamic> products) {
    final result = <Map<String, dynamic>>[];
    for (final product in products) {
      try {
        final p = product as Map<String, dynamic>;
        final cats = p['categories'] as List?;
        final firstCat = (cats != null && cats.isNotEmpty)
            ? cats.first as Map<String, dynamic>
            : null;
        final catId = firstCat?['id']?.toString() ?? '';
        final catName = firstCat?['name']?.toString() ?? '';

        final price = (p['price'] ?? 0).toDouble();
        final currentPrice = (p['currentPrice'] ?? price).toDouble();
        final hasDiscount = currentPrice < price;
        final imageUrl = p['imageUrl']?.toString();

        result.add({
          'id': p['id']?.toString() ?? '',
          'nomi': p['name'] ?? '',
          'tarifi': p['description'] ?? '',
          'narxi': price,
          'chegirma_narxi': hasDiscount ? currentPrice : null,
          'kategoriya_nomi': catName,
          'kategoriya_id': catId,
          'holati': p['isAvailable'] ?? true,
          'tayyorlash_vaqti': p['preparationTime'] ?? 15,
          'rasmlar': imageUrl != null ? [imageUrl] : [],
          'reyting': (p['rating'] ?? 4.5),
          'buyurtmalar_soni': p['orderCount'] ?? 0,
          'unit_type': p['unit'] ?? 'PIECE',
        });
      } catch (e) {
        debugPrint('Product mapping error: $e | data: $product');
      }
    }
    return result;
  }

  void _onCategorySelected(String categoryName) {
    if (_selectedCategory == categoryName) return;
    setState(() {
      _selectedCategory = categoryName;
      _currentPage = 0;
    });
    _loadProducts();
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
          Expanded(child:_isLoading
              ? Center(
            child: SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(),
            ),
          )
              :  _buildContent()),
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
                'Menyu',
                style: GoogleFonts.arvo(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),

              Text(
                'Jami ${(_categories.length - 1).clamp(0, 9999)} ta kategoriya',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Qidiruv
          Container(
            width: 240,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Taom qidirish...',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded,
                    size: 18, color: AppColors.textMuted),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Yangi taom
          MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _showAddFoodDialog(null, false),
                child:  Container(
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
                        'Yangi taom',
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

          const ProfilIconWidget(),        ],
      ),
    );
  }

  Widget _buildContent() {
    final size = MediaQuery.of(context).size;
    final crossAxisCount =
    size.width > 1400 ? 4 : (size.width > 1100 ? 3 : 2);

    return RefreshIndicator(
      onRefresh: () async {
        _currentPage = 0;
        await _loadProducts();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            // ── Faqat filter kategoriyalari (CRUD yo'q) ──
            _buildCategoriesFilterRow(),
            const SizedBox(height: 20),
            _buildGridHeader(),
            const SizedBox(height: 14),
            SingleChildScrollView(
              physics:  AlwaysScrollableScrollPhysics(),

              child: Column(
                children: [
                  _buildFoodsGrid(crossAxisCount),
                  const SizedBox(height: 20),
                  _buildPagination(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Kategoriya filter qatori (faqat tanlash, edit/delete yo'q) ──
  Widget _buildCategoriesFilterRow() {
    if (_categoriesLoading) {
      return const SizedBox(
        height: 45,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (_categories.isEmpty) {
      return const SizedBox(
        height: 45,
        child: Center(child: Text("Kategoriya yo'q")),
      );
    }
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final selected = _selectedCategory == cat.name;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _onCategorySelected(cat.name!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : null,
                  color: selected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : Colors.grey.shade200,
                    width: 1.5,
                  ),
                  boxShadow: selected
                      ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.category_rounded,
                      size: 14,
                      color: selected ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cat.name!,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF1A1D2E),
                        fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
                      ),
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

  // ── Grid sarlavhasi ───────────────────────
  Widget _buildGridHeader() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primary, AppColors.primary600],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          _selectedCategory == 'Barchasi'
              ? 'Barcha taomlar'
              : _selectedCategory,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
            border:
            Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Text(
            '${_filteredTaomlar.length} ta',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Spacer(),
        Text(
          'Jami: $_totalElements ta',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  // ── Grid / xato / loading holatlari ──────
  Widget _buildFoodsGrid(int crossAxisCount) {
    if (_isLoading) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_isNoInternet) {
      return _buildStatusMessage(
        icon: Icons.wifi_off_rounded,
        color: Colors.orange,
        title: "Internet aloqasi yo'q",
        subtitle: "Internetni tekshirib qaytadan urinib ko'ring",
        onRetry: () {
          _currentPage = 0;
          _loadProducts();
        },
      );
    }
    if (_isServerError) {
      return _buildStatusMessage(
        icon: Icons.cloud_off_rounded,
        color: AppColors.red,
        title: 'Server ishlamayapti',
        subtitle:
        "Server bilan bog'lanib bo'lmadi. Keyinroq urinib ko'ring",
        onRetry: () {
          _currentPage = 0;
          _loadProducts();
        },
      );
    }
    if (_filteredTaomlar.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'Mahsulotlar mavjud emas',
            style: TextStyle(color: AppColors.textMuted, fontSize: 16),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        double totalSpacing = (crossAxisCount - 1) * 16;
        double itemWidth =
            (constraints.maxWidth - totalSpacing) / crossAxisCount;
        double dynamicHeight = (itemWidth / (6 / 5)) + 130;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: dynamicHeight,
          ),
          itemCount: _filteredTaomlar.length,
          itemBuilder: (context, index) {
            final taom = _filteredTaomlar[index];
            return _FoodCard(
              key: ValueKey(taom['id']),
              taom: taom,
              isHovered: _hoveredIndex == index,
              onHover: (v) =>
                  setState(() => _hoveredIndex = v ? index : -1),
              onEdit: () => _showAddFoodDialog(taom, false),
              onDuplicate: () => _showAddFoodDialog(taom, true),
              onDelete: () => _showDeleteProductDialog(taom['id']),
              onToggle: () => _toggleProductStatus(taom['id']),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusMessage({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onRetry,
  }) {
    return SizedBox(
      height: 280,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style:
              const TextStyle(color: AppColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Qayta urinish'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Pagination ────────────────────────────
  Widget _buildPagination() {
    if (_totalPages <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentPage > 0
              ? () {
            setState(() => _currentPage--);
            _loadProducts();
          }
              : null,
          icon: const Icon(Icons.chevron_left),
          color:
          _currentPage > 0 ? AppColors.primary : AppColors.textMuted,
        ),
        const SizedBox(width: 8),
        Text(
          '${_currentPage + 1} / $_totalPages',
          style: const TextStyle(
              fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _currentPage < _totalPages - 1
              ? () {
            setState(() => _currentPage++);
            _loadProducts();
          }
              : null,
          icon: const Icon(Icons.chevron_right),
          color: _currentPage < _totalPages - 1
              ? AppColors.primary
              : AppColors.textMuted,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // Holat o'zgartirish
  // ─────────────────────────────────────────
  Future<void> _toggleProductStatus(String productId) async {
    final taom = _productsMap[productId];
    if (taom == null) return;
    final newStatus = !(taom['holati'] as bool);
    setState(() => _productsMap[productId]!['holati'] = newStatus);
    try {
      final response = await _productService.toggleProductStatus(
        id: productId,
        isAvailable: newStatus,
      );
      if (response.success != true && mounted) {
        setState(() => _productsMap[productId]!['holati'] = !newStatus);
        _showSnackbar("Holat o'zgartirishda xatolik", isError: true);
      } else {
        _showSnackbar(newStatus ? 'Taom aktivlashtirildi' : "Taom o'chirildi");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _productsMap[productId]!['holati'] = !newStatus);
        _showSnackbar('Xatolik: $e', isError: true);
      }
    }
  }

  // ─────────────────────────────────────────
  // Mahsulot o'chirish
  // ─────────────────────────────────────────
  Future<void> _showDeleteProductDialog(String productId) async {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Taomni o'chirish"),
        content: const Text("Bu taomni o'chirmoqchimisiz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final response =
                await _productService.deleteProduct(productId);
                if (response.success == true && mounted) {
                  setState(() {
                    _productsMap.remove(productId);
                    _productOrder.remove(productId);
                    if (_totalElements > 0) _totalElements--;
                  });
                  _showSnackbar("Taom o'chirildi");
                } else {
                  _showSnackbar(
                      response.message ?? 'Xatolik yuz berdi',
                      isError: true);
                }
              } catch (e) {
                if (mounted) _showSnackbar('Xatolik: $e', isError: true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text("O'chirish"),
          ),
        ],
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
        backgroundColor: isError ? AppColors.red : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Taom qo'shish / tahrirlash dialog
  // ─────────────────────────────────────────
  void _showAddFoodDialog(Map<String, dynamic>? taom, bool isDuplicate) {
    final kategoriyalar = _categories
        .where((c) => c.id != '0')
        .map((c) => {'id': c.id!, 'name': c.name!})
        .toList();

    if (kategoriyalar.isEmpty) {
      _showSnackbar("Avval kategoriya qo'shing", isError: true);
      return;
    }

    final kategoriyaMap = {
      for (final c in kategoriyalar) c['name']!: c['id']!
    };
    final kategoriyaNomlari =
    kategoriyalar.map((c) => c['name']!).toList();

    String selectedCategory = taom?['kategoriya_nomi'] ?? '';
    if (!kategoriyaNomlari.contains(selectedCategory)) {
      selectedCategory = kategoriyaNomlari.first;
    }
    String selectedUnitType = taom?['unit_type'] ?? 'PIECE';

    final nomiCtrl = TextEditingController(
      text:
      isDuplicate ? '${taom?['nomi']} (nusxa)' : (taom?['nomi'] ?? ''),
    );
    final tarifiCtrl =
    TextEditingController(text: taom?['tarifi'] ?? '');
    final narxiCtrl = TextEditingController(
      text: taom != null
          ? (taom['narxi'] as double).toStringAsFixed(0)
          : '',
    );
    final tayyorlashCtrl = TextEditingController(
      text: taom?['tayyorlash_vaqti']?.toString() ?? '15',
    );

    File? pickedFile;
    Uint8List? pickedBytes;
    bool isSaving = false;
    final isEdit = taom != null && !isDuplicate;
    final String? productId = taom?['id'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final hasImage =
          kIsWeb ? pickedBytes != null : pickedFile != null;

          Future<void> pickImage() async {
            final picker = ImagePicker();
            final picked = await picker.pickImage(
                source: ImageSource.gallery, imageQuality: 80);
            if (picked == null) return;
            if (kIsWeb) {
              pickedBytes = await picked.readAsBytes();
            } else {
              pickedFile = File(picked.path);
            }
            setS(() {});
          }

          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24)),
            insetPadding: const EdgeInsets.all(20),
            child: Container(

              width: 480,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.grey.shade50,

              ),
              constraints: const BoxConstraints(maxHeight: 800),
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primary600
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isDuplicate
                                ? Icons.copy_rounded
                                : (isEdit
                                ? Icons.edit_rounded
                                : Icons.add_rounded),
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                           isEdit
                                ? 'Taomni tahrirlash'
                                : "Yangi taom qo'shish",
                            style: GoogleFonts.arvo(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded,color: Colors.black,size: 20,),
                          color: Colors.blueGrey.shade50,



                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: Colors.grey,
                                width: 0.6
                              )

                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Rasm ──
                    GestureDetector(
                      onTap: pickImage,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasImage
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                              width: hasImage ? (3/2) : (2/3),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: hasImage
                                ? (kIsWeb
                                ? Image.memory(pickedBytes!,
                                fit: BoxFit.cover)
                                : Image.file(pickedFile!,
                                fit: BoxFit.cover))
                                : const Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Icon(
                                    Icons.add_photo_alternate_rounded,
                                    color: AppColors.textMuted,
                                    size: 36),
                                SizedBox(height: 10),
                                Text('Rasm tanlash *',
                                    style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 14)),
                              ],
                            ) ,
                            ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Taom nomi ──
                    TextField(
                      controller: nomiCtrl,
                      decoration: _fieldDeco(
                          'Taom nomi *', Icons.restaurant_rounded),
                    ),
                    const SizedBox(height: 12),

                    // ── Ta'rif ──
                    TextField(
                      controller: tarifiCtrl,
                      maxLines: 2,
                      decoration: _fieldDeco(
                          "Ta'rifi", Icons.description_rounded),
                    ),
                    const SizedBox(height: 12),

                    // ── Narx + Kategoriya ──
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: narxiCtrl,
                            keyboardType: TextInputType.number,
                            decoration: _fieldDeco(
                                "Narxi (so'm) *",
                                Icons.attach_money_rounded),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCategory,
                            decoration: _fieldDeco(
                                'Kategoriya *', Icons.category_rounded),
                            items: kategoriyaNomlari.map((name) {
                              return DropdownMenuItem<String>(
                                value: name,
                                child: Text(name,
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null)
                                setS(() => selectedCategory = v);
                            },
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(8),
                            dropdownColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Tayyorlash vaqti ──
                    TextField(
                      controller: tayyorlashCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDeco(
                          'Tayyorlash vaqti (daqiqa)',
                          Icons.timer_rounded),
                    ),
                    const SizedBox(height: 12),

                    // ── O'lchov turi ──
                    DropdownButtonFormField<String>(
                      initialValue: selectedUnitType,
                      decoration: _fieldDeco(
                          "O'lchov turi *", Icons.straighten_rounded),
                      borderRadius: BorderRadius.circular(8),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                          value: 'KG',
                          child: Text('KG — Kilogramm',
                              style: TextStyle(fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'PIECE',
                          child: Text('PIECE — Dona',
                              style: TextStyle(fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'SIZE',
                          child: Text("SIZE — O'lcham",
                              style: TextStyle(fontSize: 13)),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setS(() => selectedUnitType = v);
                      },
                    ),
                    const SizedBox(height: 24),

                    // ── Tugmalar ──
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              side: const BorderSide(
                                  color: AppColors.border),
                              foregroundColor: AppColors.textSecondary,
                            ),
                            child: const Text('Bekor qilish',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                              if (nomiCtrl.text.trim().isEmpty) {
                                _showSnackbar('Taom nomini kiriting',
                                    isError: true);
                                return;
                              }
                              final narx = double.tryParse(
                                  narxiCtrl.text.trim());
                              if (narx == null || narx <= 0) {
                                _showSnackbar(
                                    "Narxni to'g'ri kiriting",
                                    isError: true);
                                return;
                              }
                              if (selectedCategory.isEmpty) {
                                _showSnackbar('Kategoriya tanlang',
                                    isError: true);
                                return;
                              }
                              if (!isEdit &&
                                  pickedFile == null &&
                                  pickedBytes == null) {
                                _showSnackbar(
                                    'Rasm tanlash majburiy',
                                    isError: true);
                                return;
                              }

                              setS(() => isSaving = true);

                              try {
                                final catId =
                                kategoriyaMap[selectedCategory];
                                if (catId == null ||
                                    catId.isEmpty) {
                                  _showSnackbar(
                                      'Kategoriya topilmadi, qayta tanlang',
                                      isError: true);
                                  setS(() => isSaving = false);
                                  return;
                                }

                                final productData =
                                <String, dynamic>{
                                  'name': nomiCtrl.text.trim(),
                                  'description':
                                  tarifiCtrl.text.trim(),
                                  'price': narx,
                                  'unit': selectedUnitType,
                                  'categoryIds': [catId],
                                };

                                dio.MultipartFile? image;
                                if (!kIsWeb &&
                                    pickedFile != null) {
                                  image =
                                  await dio.MultipartFile.fromFile(
                                    pickedFile!.path,
                                    filename: pickedFile!.path
                                        .split('/')
                                        .last,
                                  );
                                } else if (kIsWeb &&
                                    pickedBytes != null) {
                                  image =
                                      dio.MultipartFile.fromBytes(
                                        pickedBytes!,
                                        filename: 'image.jpg',
                                      );
                                }

                                ProductModel response;
                                if (isEdit &&
                                    productId != null) {
                                  response = await _productService
                                      .updateProduct(
                                    id: productId,
                                    productData: productData,
                                    image: image,
                                  );
                                } else {
                                  response = await _productService
                                      .createProduct(
                                    productData: productData,
                                    image: image,
                                  );
                                }

                                if (!ctx.mounted) return;

                                if (response.success == true) {
                                  Navigator.pop(ctx);
                                  if (isEdit &&
                                      productId != null) {
                                    setState(() {
                                      _productsMap[productId] = {
                                        ..._productsMap[
                                        productId]!,
                                        'nomi':
                                        nomiCtrl.text.trim(),
                                        'tarifi':
                                        tarifiCtrl.text.trim(),
                                        'narxi': narx,
                                        'kategoriya_nomi':
                                        selectedCategory,
                                        'kategoriya_id':
                                        kategoriyaMap[
                                        selectedCategory],
                                        'tayyorlash_vaqti':
                                        int.tryParse(
                                            tayyorlashCtrl
                                                .text) ??
                                            15,
                                      };
                                    });
                                    _showSnackbar('Taom yangilandi');
                                  } else {
                                    _loadProducts();
                                    _showSnackbar(isDuplicate
                                        ? 'Nusxa olindi'
                                        : "Taom qo'shildi");
                                  }
                                } else {
                                  _showSnackbar(
                                      response.message ??
                                          'Xatolik yuz berdi',
                                      isError: true);
                                }
                              } catch (e) {
                                if (ctx.mounted) {
                                  _showSnackbar(
                                    'Xatolik: ${e.toString().replaceAll('Exception: ', '')}',
                                    isError: true,
                                  );
                                }
                              } finally {
                                setS(() => isSaving = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: isSaving
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white),
                            )
                                : Text(
                              isDuplicate
                                  ? 'Nusxa olish'
                                  : (isEdit
                                  ? 'Saqlash'
                                  : "Qo'shish"),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14),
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

  static InputDecoration _fieldDeco(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle:
        const TextStyle(color: AppColors.textMuted, fontSize: 13),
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
          borderSide:
          const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}

// ─────────────────────────────────────────────
// _FoodCard
// ─────────────────────────────────────────────
class _FoodCard extends StatelessWidget {
  final Map<String, dynamic> taom;
  final bool isHovered;
  final void Function(bool) onHover;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _FoodCard({
    super.key,
    required this.taom,
    required this.isHovered,
    required this.onHover,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final bool mavjud = taom['holati'] == true;
    final double narx = (taom['narxi'] ?? 0).toDouble();
    final double? chegirmaNarxi = taom['chegirma_narxi'] != null
        ? (taom['chegirma_narxi'] as num).toDouble()
        : null;
    final double joriyNarx = chegirmaNarxi ?? narx;
    final bool chegirma = chegirmaNarxi != null;
    final int chegirmaFoiz = chegirma && narx > 0
        ? ((narx - chegirmaNarxi) / narx * 100).round()
        : 0;

    String? imageUrl;
    final rasmlar = taom['rasmlar'] as List?;
    if (rasmlar != null && rasmlar.isNotEmpty) {
      imageUrl = rasmlar.first.toString();
    }

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform:
        Matrix4.identity()..translate(0.0, isHovered ? -4.0 : 0.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHovered
                ? (mavjud
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.red.withValues(alpha: 0.4))
                : (mavjud
                ? AppColors.primary.withValues(alpha: 0.2)
                : AppColors.border),
            width: isHovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isHovered
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : AppColors.shadowLight,
              blurRadius: isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Rasm ──
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
                  child: AspectRatio(
                    aspectRatio: 6 / 5,
                    child: imageUrl != null
                        ? _NetworkImageWithAuth(imageUrl: imageUrl)
                        : Container(
                      color: AppColors.slate100,
                      child: const Icon(
                          Icons.image_not_supported_rounded,
                          color: AppColors.textMuted,
                          size: 32),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                  ),
                ),
                // Holat badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: mavjud ? AppColors.primary : AppColors.red,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (mavjud
                              ? AppColors.primary
                              : AppColors.red)
                              .withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          mavjud
                              ? Icons.check_rounded
                              : Icons.close_rounded,
                          color: Colors.white,
                          size: 10,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          mavjud ? 'Mavjud' : 'Mavjud emas',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                // Chegirma badge
                if (chegirma && chegirmaFoiz > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [AppColors.red, Colors.orange]),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.red.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '-$chegirmaFoiz%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
              ],
            ),

            // ── Ma'lumotlar ──
            Padding(
              padding: const EdgeInsets.only(
                  left: 12, top: 10, right: 12, bottom: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          taom['nomi'] ?? '',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: AppColors.amber, size: 11),
                            const SizedBox(width: 2),
                            Text(
                              '${taom['reyting'] ?? 4.5}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    taom['tarifi'] ?? '',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        height: 1.3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (chegirma)
                              Text(
                                "${narx.toStringAsFixed(0)} so'm",
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            Text(
                              "${joriyNarx.toStringAsFixed(0)} so'm",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _InfoChip(
                          icon: Icons.timer_rounded,
                          label: "${taom['tayyorlash_vaqti'] ?? 15}'"),
                      const SizedBox(width: 6),
                      _InfoChip(
                          icon: Icons.shopping_bag_rounded,
                          label: '${taom['buyurtmalar_soni'] ?? 0}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _TinyBtn(
                          icon: Icons.edit_rounded,
                          color: AppColors.sky,
                          onTap: onEdit),
                      const SizedBox(width: 6),
                      _TinyBtn(
                          icon: Icons.delete_rounded,
                          color: AppColors.red,
                          onTap: onDelete),
                      const Spacer(),
                      GestureDetector(
                        onTap: onToggle,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 38,
                            height: 22,
                            decoration: BoxDecoration(
                              color: mavjud
                                  ? AppColors.primary
                                  : AppColors.slate300,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: AnimatedAlign(
                              duration: const Duration(milliseconds: 200),
                              alignment: mavjud
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.15),
                                      blurRadius: 3,
                                    ),
                                  ],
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
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Rasm: Authorization header bilan yuklanadi
// ─────────────────────────────────────────────
class _NetworkImageWithAuth extends StatefulWidget {
  final String imageUrl;
  const _NetworkImageWithAuth({required this.imageUrl});

  @override
  State<_NetworkImageWithAuth> createState() =>
      _NetworkImageWithAuthState();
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
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary),
            ),
          );
        }
        if (snap.hasData && snap.data != null) {
          return Image.memory(snap.data!, fit: BoxFit.cover);
        }
        return Container(
          color: AppColors.slate100,
          child: const Icon(Icons.broken_image_rounded,
              color: AppColors.textMuted, size: 32),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// Kichik yordamchi widgetlar
// ─────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TinyBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TinyBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
          const EdgeInsets.symmetric(vertical: 4, horizontal: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: color, size: 14),
        ),
      ),
    );
  }
}