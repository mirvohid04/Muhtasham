import 'package:flutter/material.dart';
import 'package:muhtasham_food/ui/role/super_admin/models_s/courer_add_model.dart';
import 'package:muhtasham_food/ui/role/super_admin/services_s/courer_servise.dart';
import '../../../../const/colors/app_color.dart';
import '../services_s/token_service.dart';

class KuryerlarWidget extends StatefulWidget {
  const KuryerlarWidget({super.key});

  @override
  State<KuryerlarWidget> createState() => _KuryerlarWidgetState();
}

class _KuryerlarWidgetState extends State<KuryerlarWidget>
    with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedFilter = 0;
  bool _isDisposed = false;
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  final _service = CourerServise();

  List<Map<String, dynamic>> _courerlar = [];

  final List<Color> _colors = const [
    Color(0xFF1BC261),
    Color(0xFF2196F3),
    Color(0xFFFF9800),
    Color(0xFF8B5CF6),
    Color(0xFFE53935),
    Color(0xFFFF4081),
    Color(0xFF00BCD4),
    Color(0xFFFF6F00),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadCourers();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  void _safeSetState(VoidCallback fn) {
    if (mounted && !_isDisposed) setState(fn);
  }

  Future<bool> _checkToken() async {
    final hasToken = await TokenService.hasToken();
    if (!hasToken) {
      _showSnackBar('Tizimga kirish talab qilinadi!', isError: true);
      if (mounted) Navigator.of(context).pushReplacementNamed('/login');
      return false;
    }
    return true;
  }

  Future<void> _loadCourers() async {
    if (!await _checkToken()) return;
    _safeSetState(() => _isLoading = true);

    final result = await _service.getCourers();

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];
      List list = [];

      if (data is List) {
        list = data;
      } else if (data is Map && data['content'] is List) {
        list = data['content'];
      } else if (data is Map && data['data'] is Map) {
        final inner = data['data'];
        if (inner['content'] is List) {
          list = inner['content'];
        } else if (inner is List) {
          list = inner;
        }
      } else if (data is Map && data['data'] is List) {
        list = data['data'];
      }

      _safeSetState(() {
        _courerlar = list.asMap().entries.map((e) {
          final item = Map<String, dynamic>.from(e.value as Map);
          item['rang'] = _colors[e.key % _colors.length];
          return item;
        }).toList();
        _isLoading = false;
      });
    } else {
      _safeSetState(() => _isLoading = false);
      _showSnackBar(result['message'] ?? 'Xatolik yuz berdi', isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ─── Qo'shish dialog ──────────────────────────────────────────────────────
  void _courerAddDialog() async {
    if (!await _checkToken()) return;
    if (!mounted) return;

    final nameController = TextEditingController();
    final usernameController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    final vehicleNumberController = TextEditingController();
    final carModelController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    bool obscure = true;
    String selectedCourierType = 'WALK'; // default

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text("Kuryer qo'shish"),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ism
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ism',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ism kiriting' : null,
                  ),
                  const SizedBox(height: 12),

                  // Username
                  TextFormField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Username kiriting'
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Telefon
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefon',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Telefon kiriting'
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Parol
                  TextFormField(
                    controller: passwordController,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'Parol',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setLocal(() => obscure = !obscure),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 8)
                        ? 'Kamida 8 ta belgi'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Kuryer turi Dropdown ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedCourierType,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        items: const [
                          DropdownMenuItem(
                            value: 'WALK',
                            child: Row(
                              children: [
                                Icon(Icons.directions_walk_rounded,
                                    color: Colors.blue, size: 20),
                                SizedBox(width: 8),
                                Text('WALK — Piyoda'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'AUTO',
                            child: Row(
                              children: [
                                Icon(Icons.directions_car_rounded,
                                    color: Colors.orange, size: 20),
                                SizedBox(width: 8),
                                Text('AUTO — Avtomobil'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setLocal(() => selectedCourierType = val);
                          }
                        },
                      ),
                    ),
                  ),

                  // ── AUTO tanlanganda qo'shimcha maydonlar ─────────────────
                  if (selectedCourierType == 'AUTO') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: vehicleNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Mashina raqami',
                        prefixIcon: Icon(Icons.numbers_outlined),
                        hintText: '01 A 123 BC',
                      ),
                      validator: (v) => (selectedCourierType == 'AUTO' &&
                          (v == null || v.trim().isEmpty))
                          ? 'Mashina raqamini kiriting'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: carModelController,
                      decoration: const InputDecoration(
                        labelText: 'Mashina modeli',
                        prefixIcon: Icon(Icons.directions_car_outlined),
                        hintText: 'Cobalt, Nexia...',
                      ),
                      validator: (v) => (selectedCourierType == 'AUTO' &&
                          (v == null || v.trim().isEmpty))
                          ? 'Mashina modelini kiriting'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Bekor'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final model = CourerAddModel(
                  name: nameController.text.trim(),
                  username: usernameController.text.trim(),
                  phoneNumber: phoneController.text.trim(),
                  password: passwordController.text,
                  courierType: selectedCourierType,
                  vehicleNumber: selectedCourierType == 'AUTO'
                      ? vehicleNumberController.text.trim()
                      : null,
                  carModel: selectedCourierType == 'AUTO'
                      ? carModelController.text.trim()
                      : null,
                );

                final result = await _service.createCourer(model);
                if (!mounted) return;
                Navigator.pop(ctx);
                if (result['success'] == true) {
                  _showSnackBar("✅ Kuryer qo'shildi!", isError: false);
                  _loadCourers();
                } else {
                  _showSnackBar(result['message'] ?? 'Xatolik!', isError: true);
                }
              },
              child: const Text("Qo'shish"),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tahrirlash dialog ────────────────────────────────────────────────────
  void _courerEditDialog(Map<String, dynamic> courer) async {
    if (!await _checkToken()) return;
    if (!mounted) return;

    final id = (courer['id'] ?? courer['_id'] ?? '').toString();
    final nameController = TextEditingController(text: courer['name'] ?? '');
    final usernameController =
    TextEditingController(text: courer['username'] ?? '');
    final phoneController =
    TextEditingController(text: courer['phoneNumber'] ?? '');
    final passwordController = TextEditingController();
    final vehicleNumberController =
    TextEditingController(text: courer['vehicleNumber'] ?? '');
    final carModelController =
    TextEditingController(text: courer['carModel'] ?? '');
    final formKey = GlobalKey<FormState>();

    // Backend dan kelgan courierType ni olish, yo'q bo'lsa WALK
    String selectedCourierType =
    (courer['courierType'] ?? 'WALK').toString().toUpperCase();
    if (selectedCourierType != 'AUTO') selectedCourierType = 'WALK';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text("Kuryerni tahrirlash"),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ism
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ism',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ism kiriting' : null,
                  ),
                  const SizedBox(height: 12),

                  // Username
                  TextFormField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Username kiriting'
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Telefon
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefon',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Telefon kiriting'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Kuryer turi Dropdown ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedCourierType,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        items: const [
                          DropdownMenuItem(
                            value: 'WALK',
                            child: Row(
                              children: [
                                Icon(Icons.directions_walk_rounded,
                                    color: Colors.blue, size: 20),
                                SizedBox(width: 8),
                                Text('WALK — Piyoda'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'AUTO',
                            child: Row(
                              children: [
                                Icon(Icons.directions_car_rounded,
                                    color: Colors.orange, size: 20),
                                SizedBox(width: 8),
                                Text('AUTO — Avtomobil'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setLocal(() => selectedCourierType = val);
                          }
                        },
                      ),
                    ),
                  ),

                  // ── AUTO tanlanganda qo'shimcha maydonlar ─────────────────
                  if (selectedCourierType == 'AUTO') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: vehicleNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Mashina raqami',
                        prefixIcon: Icon(Icons.numbers_outlined),
                        hintText: '01 A 123 BC',
                      ),
                      validator: (v) => (selectedCourierType == 'AUTO' &&
                          (v == null || v.trim().isEmpty))
                          ? 'Mashina raqamini kiriting'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: carModelController,
                      decoration: const InputDecoration(
                        labelText: 'Mashina modeli',
                        prefixIcon: Icon(Icons.directions_car_outlined),
                        hintText: 'Cobalt, Nexia...',
                      ),
                      validator: (v) => (selectedCourierType == 'AUTO' &&
                          (v == null || v.trim().isEmpty))
                          ? 'Mashina modelini kiriting'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Bekor'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final model = CourerAddModel(
                  name: nameController.text.trim(),
                  username: usernameController.text.trim(),
                  phoneNumber: phoneController.text.trim(),
                  password: passwordController.text,
                  courierType: selectedCourierType,
                  vehicleNumber: selectedCourierType == 'AUTO'
                      ? vehicleNumberController.text.trim()
                      : null,
                  carModel: selectedCourierType == 'AUTO'
                      ? carModelController.text.trim()
                      : null,
                );

                final result = await _service.updateCourer(id, model);
                if (!mounted) return;
                Navigator.pop(ctx);
                if (result['success'] == true) {
                  _showSnackBar("✅ Kuryer yangilandi!", isError: false);
                  _loadCourers();
                } else {
                  _showSnackBar(result['message'] ?? 'Xatolik!', isError: true);
                }
              },
              child: const Text("Saqlash"),
            ),
          ],
        ),
      ),
    );
  }

  // ─── O'chirish dialog ─────────────────────────────────────────────────────
  void _courerDeleteDialog(Map<String, dynamic> courer) async {
    if (!await _checkToken()) return;

    final id = (courer['id'] ?? courer['_id'] ?? '').toString();
    final name = courer['name'] ?? '';

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Kuryerni o'chirish"),
        content: Text("'$name' ni o'chirishni tasdiqlaysizmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final result = await _service.deleteCourer(id);
              if (!mounted) return;
              Navigator.pop(ctx);
              if (result['success'] == true) {
                _showSnackBar("🗑️ Kuryer o'chirildi!", isError: false);
                _loadCourers();
              } else {
                _showSnackBar(result['message'] ?? 'Xatolik!', isError: true);
              }
            },
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
  }

  // ─── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kuryerlar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_courerlar.length} ta kuryer',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 14),
                  ),
                ],
              ),
              const Spacer(),
              _buildSearchBar(),
              const SizedBox(width: 16),
              _buildAddButton(),
            ],
          ),
          const SizedBox(height: 20),
          _buildFilterTabs(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      width: 300,
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded,
              color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Kuryer qidirish...',
                border: InputBorder.none,
                hintStyle:
                TextStyle(color: AppColors.textSecondary, fontSize: 14),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style:
              const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              onChanged: (value) => _safeSetState(() {}),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded,
                  color: AppColors.textSecondary, size: 18),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                _searchController.clear();
                _safeSetState(() {});
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: _courerAddDialog,
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary.withBlue(180)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Yangi Kuryer',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Barchasi', 'Faol', 'Faol emas', 'Kutilmoqda'];
    final counts = [
      _courerlar.length,
      _courerlar
          .where((e) => e['status']?.toString().toUpperCase() == 'ACTIVE')
          .length,
      _courerlar
          .where((e) => e['status']?.toString().toUpperCase() == 'INACTIVE')
          .length,
      _courerlar
          .where((e) => e['status']?.toString().toUpperCase() == 'PENDING')
          .length,
    ];

    return Row(
      children: List.generate(
        filters.length,
            (index) => _buildFilterTab(filters[index], counts[index], index),
      ),
    );
  }

  Widget _buildFilterTab(String label, int count, int index) {
    final isSelected = _selectedFilter == index;

    return GestureDetector(
      onTap: () => _safeSetState(() => _selectedFilter = index),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: isSelected ? Colors.transparent : AppColors.border),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color:
                  isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _courerlar.where((courer) {
      final status = courer['status']?.toString().toUpperCase() ?? '';
      if (_selectedFilter == 1 && status != 'ACTIVE') return false;
      if (_selectedFilter == 2 && status != 'INACTIVE') return false;
      if (_selectedFilter == 3 && status != 'PENDING') return false;
      if (_searchController.text.isNotEmpty) {
        final q = _searchController.text.toLowerCase();
        final name = (courer['name'] ?? '').toString().toLowerCase();
        final phone = (courer['phoneNumber'] ?? '').toString().toLowerCase();
        return name.contains(q) || phone.contains(q);
      }
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delivery_dining_outlined,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            const Text('Kuryer topilmadi',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _courerAddDialog,
              icon: const Icon(Icons.add),
              label: const Text("Kuryer qo'shish"),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Ekran kengligiga qarab ustunlar soni
        int cols;
        if (width < 600) {
          cols = 2;
        } else if (width < 900) {
          cols = 3;
        } else if (width < 1200) {
          cols = 4;
        } else if (width < 1600) {
          cols = 5;
        } else {
          cols = 6;
        }

        // Karta kengligi va balandligi nisbati
        // Karta kengligi = (width - padding - spacing) / cols
        const double padding = 48.0;
        const double spacing = 16.0;
        final cardWidth = (width - padding - spacing * (cols - 1)) / cols;

        // Karta ichidagi content balandligi taxminan 320px
        // aspect ratio = kenglik / balandlik
        const double cardHeight = 320.0;
        final aspectRatio = cardWidth / cardHeight;

        return RefreshIndicator(
          onRefresh: _loadCourers,
          child: GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: aspectRatio,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) =>
                _buildKuryerCard(filtered[index], index),
          ),
        );
      },
    );
  }

  Widget _buildKuryerCard(Map<String, dynamic> courer, int index) {
    final bool isHovered = _hoveredIndex == index;
    final Color rang = courer['rang'] as Color;

    final String name = courer['name'] ?? '';
    final String phone = courer['phoneNumber'] ?? '';
    final String status = courer['status'] ?? '';
    final String courierType =
    (courer['courierType'] ?? 'WALK').toString().toUpperCase();
    final String carModel = courer['carModel'] ?? '';
    final String vehicleNumber = courer['vehicleNumber'] ?? '';
    final String? photoUrl = courer['photoUrl'] as String?;
    final bool isAuto = courierType == 'AUTO';

    return MouseRegion(
      onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
      onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHovered ? rang.withValues(alpha: 0.6) : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(
            color: rang.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )]
              : [BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )],
        ),
        child: Column(
          children: [
            // ── Rang chiziq ─────────────────────────────────────────────
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: rang,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ── Status + amallar ──────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatusBadge(status),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _actionIcon(
                                  icon: Icons.edit_rounded,
                                  color: AppColors.primary,
                                  onTap: () => _courerEditDialog(courer),
                                ),
                                const SizedBox(width: 4),
                                _actionIcon(
                                  icon: Icons.delete_rounded,
                                  color: Colors.red,
                                  onTap: () => _courerDeleteDialog(courer),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // ── Avatar ────────────────────────────────────────
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: rang.withValues(alpha: 0.1),
                                border: Border.all(
                                    color: rang.withValues(alpha: 0.3),
                                    width: 2),
                              ),
                              child: ClipOval(
                                child: photoUrl != null && photoUrl.isNotEmpty
                                    ? Image.network(
                                  photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _avatarPlaceholder(rang, name),
                                  loadingBuilder: (_, child, progress) {
                                    if (progress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: rang),
                                    );
                                  },
                                )
                                    : _avatarPlaceholder(rang, name),
                              ),
                            ),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: isAuto ? Colors.orange : Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.card, width: 2),
                              ),
                              child: Icon(
                                isAuto
                                    ? Icons.directions_car_rounded
                                    : Icons.directions_walk_rounded,
                                size: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // ── Ism ───────────────────────────────────────────
                        Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Tur badge ─────────────────────────────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isAuto ? Colors.orange : Colors.blue)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: (isAuto ? Colors.orange : Colors.blue)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            isAuto ? '🚗  AUTO' : '🚶  WALK',
                            style: TextStyle(
                              color: isAuto ? Colors.orange : Colors.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                        // ── Mashina (AUTO) ────────────────────────────────
                        if (isAuto &&
                            (carModel.isNotEmpty ||
                                vehicleNumber.isNotEmpty)) ...[
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color:
                                  Colors.orange.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.directions_car_outlined,
                                    size: 12, color: Colors.orange),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    [
                                      if (carModel.isNotEmpty) carModel,
                                      if (vehicleNumber.isNotEmpty)
                                        vehicleNumber,
                                    ].join(' • '),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.orange,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),

                    // ── Telefon (pastda qoladi) ──────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone_rounded, color: rang, size: 13),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              phone,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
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
    );
  }

  Widget _avatarPlaceholder(Color rang, String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      color: rang.withValues(alpha: 0.1),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
              color: rang, fontSize: 26, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _actionIcon({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }

  // ── Rasm yo'q — ismning birinchi harfi ───────────────────────────────────

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status.toUpperCase()) {
      case 'ACTIVE':
        color = AppColors.green;
        text = 'Faol';
        break;
      case 'INACTIVE':
        color = AppColors.red;
        text = 'Faol emas';
        break;
      case 'PENDING':
        color = Colors.orange;
        text = 'Kutilmoqda';
        break;
      default:
        color = Colors.grey;
        text = status.isEmpty ? "Noma'lum" : status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}