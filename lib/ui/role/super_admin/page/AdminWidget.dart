import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';
import '../models_s/admin_get_model.dart';
import '../services_s/admin_service.dart';
import '../services_s/token_service.dart';

class AdminlarWidget extends StatefulWidget {
  const AdminlarWidget({super.key});

  @override
  State<AdminlarWidget> createState() => _AdminlarWidgetState();
}

class _AdminlarWidgetState extends State<AdminlarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  bool _isDisposed = false;
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  final AdminService _service = AdminService();

  List<Map<String, dynamic>> _adminlar = [];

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
    _loadAdmins();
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
      // Login sahifasiga qaytarish
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
      return false;
    }
    return true;
  }


  Future<void> _loadAdmins() async {
    if (!await _checkToken()) return;
    _safeSetState(() => _isLoading = true);

    final result = await _service.getAdmins();


    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];  // Dio response.data

      List list = [];

      if (data is List) {
        list = data;
      }
      else if (data is Map && data['content'] is List) {
        list = data['content'];
      }
      else if (data is Map && data['data'] is Map) {
        final inner = data['data'];
        if (inner['content'] is List) {
          list = inner['content'];
        } else if (inner is List) {
          list = inner;
        }
      }
      else if (data is Map && data['data'] is List) {
        list = data['data'];
      }


      _safeSetState(() {
        _adminlar = list.asMap().entries.map((e) {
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


  void _adminAddDialog() async {
    if (!await _checkToken()) return;

    final nameController     = TextEditingController();
    final usernameController = TextEditingController();
    final phoneController    = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscure = true;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text("Admin qo'shish"),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ism',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Ism kiriting' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.alternate_email),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Username kiriting' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefon',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Telefon kiriting' : null,
                ),
                const SizedBox(height: 12),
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
                  validator: (v) =>
                  (v == null || v.length < 8) ? 'Kamida 8 ta belgi' : null,
                ),
              ],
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
              var map =  {
                  "name": nameController.text,
                "username":  usernameController.text.trim(),
                "phoneNumber": phoneController.text.trim(),
                "password": passwordController.text.trim()
              };
                final result = await _service.createAdmin(map);
                if (!mounted) return;
                Navigator.pop(ctx);
                if (result['success'] == true) {
                  _showSnackBar("✅ Admin qo'shildi!", isError: false);
                  _loadAdmins();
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


  void _adminEditDialog(Map<String, dynamic> admin) async {
    // ✅ Token tekshiruv
    if (!await _checkToken()) return;

    final id             = (admin['id'] ?? admin['_id'] ?? '').toString();
    final nameController     = TextEditingController(text: admin['name'] ?? '');
    final usernameController = TextEditingController(text: admin['username'] ?? '');
    final phoneController    = TextEditingController(text: admin['phoneNumber'] ?? '');
    final formKey = GlobalKey<FormState>();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Adminni tahrirlash"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Ism',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ism kiriting' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Username kiriting' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telefon',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Telefon kiriting' : null,
              ),
            ],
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
              final model = AdminGetModel(
                name: nameController.text.trim(),
                username: usernameController.text.trim(),
                phoneNumber: phoneController.text.trim(),
                password: '',
              );
              final result = await _service.updateAdmin(id, model);
              if (!mounted) return;
              Navigator.pop(ctx);
              if (result['success'] == true) {
                _showSnackBar("✅ Admin yangilandi!", isError: false);
                _loadAdmins();
              } else {
                _showSnackBar(result['message'] ?? 'Xatolik!', isError: true);
              }
            },
            child: const Text("Saqlash"),
          ),
        ],
      ),
    );
  }


  void _adminDeleteDialog(Map<String, dynamic> admin) async {
    if (!await _checkToken()) return;
    final id   = (admin['id'] ?? admin['_id'] ?? '').toString();
    final name = admin['name'] ?? '';

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Adminni o'chirish"),
        content: Text("'$name' ni o'chirishni tasdiqlaysizmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final result = await _service.deleteAdmin(id);
              if (!mounted) return;
              Navigator.pop(ctx);
              if (result['success'] == true) {
                _showSnackBar("🗑️ Admin o'chirildi!", isError: false);
                _loadAdmins();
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


  @override
  Widget build(BuildContext context) {
    return
      Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adminlar',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jami ${_adminlar.length} ta admin',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Search
                Container(
                  width: 30,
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
                            hintText: 'Admin qidirish...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                                color: AppColors.textSecondary, fontSize: 14),
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 14),
                          onChanged: (_) => _safeSetState(() {}),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _safeSetState(() {});
                          },
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.textSecondary, size: 18),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Add button
                GestureDetector(
                  onTap: _adminAddDialog,
                  child: Container(
                    height: 45,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withBlue(180)
                        ],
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
                          'Yangi Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      );

  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _adminlar.where((admin) {
      if (_searchController.text.isEmpty) return true;
      final q        = _searchController.text.toLowerCase();
      final name     = (admin['name']        ?? '').toString().toLowerCase();
      final username = (admin['username']    ?? '').toString().toLowerCase();
      final phone    = (admin['phoneNumber'] ?? '').toString().toLowerCase();
      return name.contains(q) || username.contains(q) || phone.contains(q);
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.people_outline,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            const Text('Admin topilmadi',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _adminAddDialog,
              icon: const Icon(Icons.add),
              label: const Text("Admin qo'shish"),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAdmins,
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: filtered.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildAdminCard(filtered[index], index),
        ),
      ),
    );
  }

  Widget _buildAdminCard(Map<String, dynamic> admin, int index) {
    final bool isHovered = _hoveredIndex == index;
    final Color rang = admin['rang'] as Color;

    final String name        = admin['name']        ?? '';
    final String username    = admin['username']    ?? '';
    final String phoneNumber = admin['phoneNumber'] ?? '';
    final String status      = admin['status']      ?? 'ACTIVE';

    return MouseRegion(
      onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
      onExit:  (_) => _safeSetState(() => _hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHovered
                ? rang.withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: rang.withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: rang.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.person_rounded, color: rang, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Admin',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.alternate_email,
                          color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(username,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(width: 16),
                      const Icon(Icons.phone_rounded,
                          color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(phoneNumber,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            _buildStatusBadge(status),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 18),
              color: AppColors.textSecondary,
              tooltip: 'Tahrirlash',
              onPressed: () => _adminEditDialog(admin),
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, size: 18),
              color: Colors.red,
              tooltip: "O'chirish",
              onPressed: () => _adminDeleteDialog(admin),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    // ✅ Backend ACTIVE/INACTIVE yuboradi (katta harf)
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
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}