import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class FiliallarWidget extends StatefulWidget {
  const FiliallarWidget({super.key});

  @override
  State<FiliallarWidget> createState() => _FiliallarWidgetState();
}

class _FiliallarWidgetState extends State<FiliallarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedFilter = 0;
  bool _isDisposed = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _filiallar = [
    {
      'id': 'F001',
      'nomi': 'Chilonzor Filiali',
      'manzil': 'Chilonzor 10, Toshkent',
      'telefon': '+998 90 123 45 67',
      'status': 'active',
      'reyting': 4.8,
      'buyurtmalar': 1243,
      'logo': Icons.store_mall_directory_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'F002',
      'nomi': 'Yunusobod Filiali',
      'manzil': 'Yunusobod 12, Toshkent',
      'telefon': '+998 91 234 56 78',
      'status': 'active',
      'reyting': 4.6,
      'buyurtmalar': 987,
      'logo': Icons.store_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'F003',
      'nomi': 'Shayxontoxur Filiali',
      'manzil': 'Shayxontoxur 5, Toshkent',
      'telefon': '+998 93 345 67 89',
      'status': 'inactive',
      'reyting': 4.3,
      'buyurtmalar': 543,
      'logo': Icons.storefront_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'F004',
      'nomi': 'Sergeli Filiali',
      'manzil': 'Sergeli 8, Toshkent',
      'telefon': '+998 94 456 78 90',
      'status': 'active',
      'reyting': 4.5,
      'buyurtmalar': 1567,
      'logo': Icons.business_center_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'F005',
      'nomi': 'Mirobod Filiali',
      'manzil': 'Mirobod 3, Toshkent',
      'telefon': '+998 95 567 89 01',
      'status': 'pending',
      'reyting': 4.2,
      'buyurtmalar': 234,
      'logo': Icons.corporate_fare_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'F006',
      'nomi': 'Yakkasaroy Filiali',
      'manzil': 'Yakkasaroy 7, Toshkent',
      'telefon': '+998 97 678 90 12',
      'status': 'active',
      'reyting': 4.7,
      'buyurtmalar': 876,
      'logo': Icons.apartment_rounded,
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
                    'Filiallar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_filiallar.length} ta filial',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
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
          const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Filial qidirish...',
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

  Widget _buildAddButton() {
    return Container(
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
      child: Row(
        children: const [
          Icon(Icons.add_rounded, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            'Yangi Filial',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Barchasi', 'Faol', 'Faol emas', 'Kutilmoqda'];
    final counts = [
      _filiallar.length,
      _filiallar.where((e) => e['status'] == 'active').length,
      _filiallar.where((e) => e['status'] == 'inactive').length,
      _filiallar.where((e) => e['status'] == 'pending').length,
    ];

    return Row(
      children: List.generate(filters.length, (index) {
        return _buildFilterTab(filters[index], counts[index], index);
      }),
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
          border: Border.all(color: isSelected ? Colors.transparent : AppColors.border),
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.2) : AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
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
    var filteredList = _filiallar.where((filial) {
      if (_selectedFilter == 1 && filial['status'] != 'active') return false;
      if (_selectedFilter == 2 && filial['status'] != 'inactive') return false;
      if (_selectedFilter == 3 && filial['status'] != 'pending') return false;

      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        final name = filial['nomi'].toString().toLowerCase();
        final address = filial['manzil'].toString().toLowerCase();
        return name.contains(searchTerm) || address.contains(searchTerm);
      }
      return true;
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.3,
      ),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        return _buildFilialCard(filteredList[index], index);
      },
    );
  }

  Widget _buildFilialCard(Map<String, dynamic> filial, int index) {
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
                ? (filial['rang'] as Color).withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: (filial['rang'] as Color).withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (filial['rang'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(filial['logo'], color: filial['rang'], size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        filial['nomi'],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            filial['reyting'].toString(),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• ${filial['buyurtmalar']} ta',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(filial['status']),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.location_on_rounded, color: AppColors.textSecondary, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    filial['manzil'],
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone_rounded, color: AppColors.textSecondary, size: 16),
                const SizedBox(width: 4),
                Text(
                  filial['telefon'],
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'active':
        color = AppColors.green;
        text = 'Faol';
        break;
      case 'inactive':
        color = AppColors.red;
        text = 'Faol emas';
        break;
      case 'pending':
        color = Colors.orange;
        text = 'Kutilmoqda';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}