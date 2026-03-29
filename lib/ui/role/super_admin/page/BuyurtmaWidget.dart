import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class BuyurtmalarWidget extends StatefulWidget {
  const BuyurtmalarWidget({super.key});

  @override
  State<BuyurtmalarWidget> createState() => _BuyurtmalarWidgetState();
}

class _BuyurtmalarWidgetState extends State<BuyurtmalarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedFilter = 0;
  bool _isDisposed = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _buyurtmalar = [
    {
      'id': '#00143',
      'mijoz': 'Alisher Karimov',
      'telefon': '+998 90 123 45 67',
      'filial': 'Chilonzor Filiali',
      'taom': 'Toshkent Osh',
      'miqdor': 2,
      'summa': '87,000',
      'status': 'yetkazildi',
      'statusColor': Color(0xFF1BC261),
      'vaqt': '10:30',
      'sana': '2024-01-15',
      'kuryer': 'Ali Valiyev',
    },
    {
      'id': '#00144',
      'mijoz': 'Malika Ahmedova',
      'telefon': '+998 91 234 56 78',
      'filial': 'Yunusobod Filiali',
      'taom': 'Lag\'mon',
      'miqdor': 1,
      'summa': '45,000',
      'status': 'qabul_qilindi',
      'statusColor': Color(0xFF2196F3),
      'vaqt': '09:45',
      'sana': '2024-01-15',
      'kuryer': 'Vali Aliyev',
    },
    {
      'id': '#00145',
      'mijoz': 'Sardor Azimov',
      'telefon': '+998 93 345 67 89',
      'filial': 'Shayxontoxur Filiali',
      'taom': 'MaxWay',
      'miqdor': 3,
      'summa': '120,000',
      'status': 'tayyorlanmoqda',
      'statusColor': Color(0xFFFF9800),
      'vaqt': '08:20',
      'sana': '2024-01-15',
      'kuryer': 'Hasan Hasanov',
    },
    {
      'id': '#00146',
      'mijoz': 'Jasur Ortiqov',
      'telefon': '+998 94 456 78 90',
      'filial': 'Sergeli Filiali',
      'taom': 'Somsa',
      'miqdor': 4,
      'summa': '12,000',
      'status': 'yolda',
      'statusColor': Color(0xFFFFC107),
      'vaqt': '18:30',
      'sana': '2024-01-14',
      'kuryer': 'Husan Husanov',
    },
    {
      'id': '#00147',
      'mijoz': 'Laylo Ergasheva',
      'telefon': '+998 95 567 89 01',
      'filial': 'Mirobod Filiali',
      'taom': 'Barak',
      'miqdor': 2,
      'summa': '35,000',
      'status': 'bekor_qilingan',
      'statusColor': Color(0xFFE53935),
      'vaqt': '15:15',
      'sana': '2024-01-14',
      'kuryer': '-',
    },
    {
      'id': '#00148',
      'mijoz': 'Nilufar Azizova',
      'telefon': '+998 97 678 90 12',
      'filial': 'Yakkasaroy Filiali',
      'taom': 'Manti',
      'miqdor': 5,
      'summa': '75,000',
      'status': 'yetkazildi',
      'statusColor': Color(0xFF1BC261),
      'vaqt': '14:20',
      'sana': '2024-01-14',
      'kuryer': 'Akmal Akmalov',
    },
    {
      'id': '#00149',
      'mijoz': 'Bobur Tursunov',
      'telefon': '+998 98 789 01 23',
      'filial': 'Chilonzor Filiali',
      'taom': 'Shashlik',
      'miqdor': 10,
      'summa': '150,000',
      'status': 'qabul_qilindi',
      'statusColor': Color(0xFF2196F3),
      'vaqt': '11:45',
      'sana': '2024-01-14',
      'kuryer': 'Karim Karimov',
    },
    {
      'id': '#00150',
      'mijoz': 'Zulfiya Mamatova',
      'telefon': '+998 99 890 12 34',
      'filial': 'Yunusobod Filiali',
      'taom': 'Norin',
      'miqdor': 2,
      'summa': '60,000',
      'status': 'tayyorlanmoqda',
      'statusColor': Color(0xFFFF9800),
      'vaqt': '09:10',
      'sana': '2024-01-14',
      'kuryer': 'Sardor Sadiqov',
    },
    {
      'id': '#00151',
      'mijoz': 'Akmal Karimov',
      'telefon': '+998 90 901 23 45',
      'filial': 'Sergeli Filiali',
      'taom': 'Dolma',
      'miqdor': 3,
      'summa': '90,000',
      'status': 'yolda',
      'statusColor': Color(0xFFFFC107),
      'vaqt': '19:30',
      'sana': '2024-01-13',
      'kuryer': 'Jasur Jumayev',
    },
    {
      'id': '#00152',
      'mijoz': 'Malika Ahmedova',
      'telefon': '+998 91 012 34 56',
      'filial': 'Mirobod Filiali',
      'taom': 'Qozon Kabob',
      'miqdor': 1,
      'summa': '55,000',
      'status': 'yetkazildi',
      'statusColor': Color(0xFF1BC261),
      'vaqt': '16:15',
      'sana': '2024-01-13',
      'kuryer': 'Bekzod Bekov',
    },
    {
      'id': '#00153',
      'mijoz': 'Sardor Azimov',
      'telefon': '+998 93 123 45 67',
      'filial': 'Yakkasaroy Filiali',
      'taom': 'Jiz',
      'miqdor': 2,
      'summa': '80,000',
      'status': 'bekor_qilingan',
      'statusColor': Color(0xFFE53935),
      'vaqt': '13:40',
      'sana': '2024-01-13',
      'kuryer': '-',
    },
    {
      'id': '#00154',
      'mijoz': 'Rustam Rustamov',
      'telefon': '+998 94 234 56 78',
      'filial': 'Chilonzor Filiali',
      'taom': 'Dimlama',
      'miqdor': 3,
      'summa': '105,000',
      'status': 'qabul_qilindi',
      'statusColor': Color(0xFF2196F3),
      'vaqt': '12:00',
      'sana': '2024-01-13',
      'kuryer': 'Shoxrux Shokirov',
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
    final todayCount = _buyurtmalar.where((e) => e['sana'] == '2024-01-15').length;
    final ongoingCount = _buyurtmalar.where((e) =>
    e['status'] == 'qabul_qilindi' || e['status'] == 'tayyorlanmoqda' || e['status'] == 'yolda').length;
    final deliveredCount = _buyurtmalar.where((e) => e['status'] == 'yetkazildi').length;
    final cancelledCount = _buyurtmalar.where((e) => e['status'] == 'bekor_qilingan').length;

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
                    'Buyurtmalar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_buyurtmalar.length} ta buyurtma',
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
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatItem(Icons.today_rounded, 'Bugun', todayCount.toString(), AppColors.primary),
              const SizedBox(width: 16),
              _buildStatItem(Icons.pending_actions_rounded, 'Jarayonda', ongoingCount.toString(), Colors.orange),
              const SizedBox(width: 16),
              _buildStatItem(Icons.check_circle_rounded, 'Yetkazilgan', deliveredCount.toString(), AppColors.green),
              const SizedBox(width: 16),
              _buildStatItem(Icons.cancel_rounded, 'Bekor qilingan', cancelledCount.toString(), AppColors.red),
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
                hintText: 'Buyurtma ID yoki mijoz...',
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

  Widget _buildStatItem(IconData icon, String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Barchasi', 'Yangi', 'Qabul qilingan', 'Tayyorlanmoqda', 'Yo\'lda', 'Yetkazilgan', 'Bekor qilingan'];
    final statusKeys = ['all', 'qabul_qilindi', 'tayyorlanmoqda', 'yolda', 'yetkazildi', 'bekor_qilingan'];

    final counts = [
      _buyurtmalar.length,
      _buyurtmalar.where((e) => e['status'] == 'qabul_qilindi').length,
      _buyurtmalar.where((e) => e['status'] == 'tayyorlanmoqda').length,
      _buyurtmalar.where((e) => e['status'] == 'yolda').length,
      _buyurtmalar.where((e) => e['status'] == 'yetkazildi').length,
      _buyurtmalar.where((e) => e['status'] == 'bekor_qilingan').length,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterTab(filters[0], _buyurtmalar.length, 0),
          ...List.generate(statusKeys.length, (index) {
            return _buildFilterTab(filters[index + 1], counts[index], index + 1);
          }),
        ],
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
    var filteredList = _buyurtmalar.where((buyurtma) {
      // Status filter
      if (_selectedFilter == 1 && buyurtma['status'] != 'qabul_qilindi') return false;
      if (_selectedFilter == 2 && buyurtma['status'] != 'tayyorlanmoqda') return false;
      if (_selectedFilter == 3 && buyurtma['status'] != 'yolda') return false;
      if (_selectedFilter == 4 && buyurtma['status'] != 'yetkazildi') return false;
      if (_selectedFilter == 5 && buyurtma['status'] != 'bekor_qilingan') return false;

      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        final id = buyurtma['id'].toString().toLowerCase();
        final mijoz = buyurtma['mijoz'].toString().toLowerCase();
        final telefon = buyurtma['telefon'].toString().toLowerCase();
        return id.contains(searchTerm) || mijoz.contains(searchTerm) || telefon.contains(searchTerm);
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Table header
        Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _buildHeaderCell('ID', flex: 1),
              _buildHeaderCell('MIJOZ', flex: 2),
              _buildHeaderCell('FILIAL', flex: 2),
              _buildHeaderCell('TAOM', flex: 2),
              _buildHeaderCell('SUMMA', flex: 1),
              _buildHeaderCell('HOLAT', flex: 1),
              _buildHeaderCell('KURYER', flex: 1),
              _buildHeaderCell('VAQT', flex: 1),
            ],
          ),
        ),

        // Buyurtmalar list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: filteredList.length > 10 ? 10 : filteredList.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildBuyurtmaCard(filteredList[index], index),
              );
            },
          ),
        ),

        // "Yana bor" xabari
        if (filteredList.length > 10)
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Yana ${filteredList.length - 10} ta buyurtma bor',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildBuyurtmaCard(Map<String, dynamic> buyurtma, int index) {
    final bool isHovered = _hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
      onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHovered
                ? (buyurtma['statusColor'] as Color).withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: (buyurtma['statusColor'] as Color).withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Text(
                buyurtma['id'],
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    buyurtma['mijoz'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    buyurtma['telefon'],
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                buyurtma['filial'],
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    buyurtma['taom'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'x${buyurtma['miqdor']}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                '${buyurtma['summa']} so\'m',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: _buildStatusBadge(buyurtma['status'], buyurtma['statusColor']),
            ),
            Expanded(
              flex: 1,
              child: Text(
                buyurtma['kuryer'],
                style:  TextStyle(
                  color: buyurtma['kuryer'] == '-' ? AppColors.red : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: buyurtma['kuryer'] == '-' ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Text(
                    buyurtma['vaqt'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    buyurtma['sana'],
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    String text;

    switch (status) {
      case 'qabul_qilindi':
        text = 'Qabul qilindi';
        break;
      case 'tayyorlanmoqda':
        text = 'Tayyorlanmoqda';
        break;
      case 'yolda':
        text = 'Yo\'lda';
        break;
      case 'yetkazildi':
        text = 'Yetkazildi';
        break;
      case 'bekor_qilingan':
        text = 'Bekor qilingan';
        break;
      default:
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
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}