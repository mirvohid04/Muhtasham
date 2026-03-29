import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class MijozlarWidget extends StatefulWidget {
  const MijozlarWidget({super.key});

  @override
  State<MijozlarWidget> createState() => _MijozlarWidgetState();
}

class _MijozlarWidgetState extends State<MijozlarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  bool _isDisposed = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _mijozlar = [
    {
      'id': 'M001',
      'ism': 'Akmal Karimov',
      'telefon': '+998 90 123 45 67',
      'email': 'akmal@mail.com',
      'manzil': 'Chilonzor 10, Toshkent',
      'buyurtmalar': 23,
      'umumiy': '1,250,000',
      'oxirgi': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'M002',
      'ism': 'Zulfiya Mamatova',
      'telefon': '+998 91 234 56 78',
      'email': 'zulfiya@mail.com',
      'manzil': 'Yunusobod 12, Toshkent',
      'buyurtmalar': 15,
      'umumiy': '890,000',
      'oxirgi': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'M003',
      'ism': 'Bobur Tursunov',
      'telefon': '+998 93 345 67 89',
      'email': 'bobur@mail.com',
      'manzil': 'Shayxontoxur 5, Toshkent',
      'buyurtmalar': 8,
      'umumiy': '420,000',
      'oxirgi': '2024-01-13',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'M004',
      'ism': 'Nilufar Azizova',
      'telefon': '+998 94 456 78 90',
      'email': 'nilufar@mail.com',
      'manzil': 'Sergeli 8, Toshkent',
      'buyurtmalar': 31,
      'umumiy': '1,780,000',
      'oxirgi': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'M005',
      'ism': 'Sarvar Olimov',
      'telefon': '+998 95 567 89 01',
      'email': 'sarvar@mail.com',
      'manzil': 'Mirobod 3, Toshkent',
      'buyurtmalar': 12,
      'umumiy': '650,000',
      'oxirgi': '2024-01-12',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'M006',
      'ism': 'Dilnoza Rahimova',
      'telefon': '+998 97 678 90 12',
      'email': 'dilnoza@mail.com',
      'manzil': 'Yakkasaroy 7, Toshkent',
      'buyurtmalar': 19,
      'umumiy': '1,050,000',
      'oxirgi': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF4081),
    },
    {
      'id': 'M007',
      'ism': 'Jasur Ortiqov',
      'telefon': '+998 98 789 01 23',
      'email': 'jasur@mail.com',
      'manzil': 'Chilonzor 15, Toshkent',
      'buyurtmalar': 7,
      'umumiy': '380,000',
      'oxirgi': '2024-01-11',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'M008',
      'ism': 'Laylo Ergasheva',
      'telefon': '+998 99 890 12 34',
      'email': 'laylo@mail.com',
      'manzil': 'Yunusobod 8, Toshkent',
      'buyurtmalar': 25,
      'umumiy': '1,450,000',
      'oxirgi': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'M009',
      'ism': 'Shahzod Komilov',
      'telefon': '+998 90 901 23 45',
      'email': 'shahzod@mail.com',
      'manzil': 'Sergeli 12, Toshkent',
      'buyurtmalar': 16,
      'umumiy': '920,000',
      'oxirgi': '2024-01-13',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'M010',
      'ism': 'Malika Ahmedova',
      'telefon': '+998 91 012 34 56',
      'email': 'malika@mail.com',
      'manzil': 'Mirobod 5, Toshkent',
      'buyurtmalar': 11,
      'umumiy': '580,000',
      'oxirgi': '2024-01-12',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'M011',
      'ism': 'Sardor Azimov',
      'telefon': '+998 93 123 45 67',
      'email': 'sardor@mail.com',
      'manzil': 'Yakkasaroy 10, Toshkent',
      'buyurtmalar': 14,
      'umumiy': '780,000',
      'oxirgi': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'M012',
      'ism': 'Rustam Rustamov',
      'telefon': '+998 94 234 56 78',
      'email': 'rustam@mail.com',
      'manzil': 'Chilonzor 20, Toshkent',
      'buyurtmalar': 28,
      'umumiy': '1,650,000',
      'oxirgi': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF4081),
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    if (mounted && !_isDisposed) {
      setState(fn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildContent(),
        ),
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
                    'Mijozlar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_mijozlar.length} ta mijoz',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _buildSearchBar(),
            ],
          ),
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
          const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Mijoz qidirish...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              onChanged: (value) => _safeSetState(() {}),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18),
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

  Widget _buildContent() {
    var filteredList = _mijozlar.where((mijoz) {
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        final name = mijoz['ism'].toString().toLowerCase();
        final telefon = mijoz['telefon'].toString().toLowerCase();
        return name.contains(searchTerm) || telefon.contains(searchTerm);
      }
      return true;
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: filteredList.length > 8 ? 8 : filteredList.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildMijozCard(filteredList[index], index),
        );
      },
    );
  }

  Widget _buildMijozCard(Map<String, dynamic> mijoz, int index) {
    final bool isHovered = _hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
      onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHovered
                ? (mijoz['rang'] as Color).withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: (mijoz['rang'] as Color).withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (mijoz['rang'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(mijoz['avatar'], color: mijoz['rang'], size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        mijoz['ism'],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          mijoz['id'],
                          style: const TextStyle(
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
                      Icon(Icons.phone_rounded, color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        mijoz['telefon'],
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.email_rounded, color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        mijoz['email'],
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          mijoz['manzil'],
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    mijoz['buyurtmalar'].toString(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'buyurtma',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    mijoz['umumiy'],
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'so\'m',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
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