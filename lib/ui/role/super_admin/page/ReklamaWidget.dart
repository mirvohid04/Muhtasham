import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class ReklamaWidget extends StatefulWidget {
  const ReklamaWidget({super.key});

  @override
  State<ReklamaWidget> createState() => _ReklamaWidgetState();
}

class _ReklamaWidgetState extends State<ReklamaWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedFilter = 0;
  bool _isDisposed = false;

  final List<Map<String, dynamic>> _reklamalar = [
    {
      'id': 'R001',
      'nomi': 'Ramazon Aksiyasi',
      'turi': 'Chegirma',
      'filial': 'Barcha filiallar',
      'chegirma': '20%',
      'boshlanish': '2024-03-01',
      'tugash': '2024-04-01',
      'status': 'active',
      'byudjet': '5,000,000',
      'sarflangan': '2,300,000',
      'korishlar': 12430,
      'bosinglar': 2345,
      'icon': Icons.campaign_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'R002',
      'nomi': 'Yangi Filial Ochilishi',
      'turi': 'Tantana',
      'filial': 'Chilonzor Filiali',
      'chegirma': '15%',
      'boshlanish': '2024-02-15',
      'tugash': '2024-02-28',
      'status': 'active',
      'byudjet': '3,000,000',
      'sarflangan': '2,800,000',
      'korishlar': 8750,
      'bosinglar': 1456,
      'icon': Icons.celebration_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'R003',
      'nomi': 'Kechki Buyurtmalar',
      'turi': 'Chegirma',
      'filial': 'Yunusobod Filiali',
      'chegirma': '10%',
      'boshlanish': '2024-02-01',
      'tugash': '2024-02-29',
      'status': 'active',
      'byudjet': '2,000,000',
      'sarflangan': '1,200,000',
      'korishlar': 5432,
      'bosinglar': 876,
      'icon': Icons.nightlife_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'R004',
      'nomi': 'Oilaviy Aksiya',
      'turi': 'Maxsus Taklif',
      'filial': 'Barcha filiallar',
      'chegirma': '25%',
      'boshlanish': '2024-01-01',
      'tugash': '2024-01-31',
      'status': 'ended',
      'byudjet': '8,000,000',
      'sarflangan': '7,800,000',
      'korishlar': 25678,
      'bosinglar': 4567,
      'icon': Icons.family_restroom_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'R005',
      'nomi': 'Birinchi Buyurtma',
      'turi': 'Bonus',
      'filial': 'Barcha filiallar',
      'chegirma': '30%',
      'boshlanish': '2024-02-10',
      'tugash': '2024-03-10',
      'status': 'pending',
      'byudjet': '4,000,000',
      'sarflangan': '0',
      'korishlar': 0,
      'bosinglar': 0,
      'icon': Icons.card_giftcard_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'R006',
      'nomi': 'Do\'stlarni Taklif Qil',
      'turi': 'Referal',
      'filial': 'Barcha filiallar',
      'chegirma': '50,000',
      'boshlanish': '2024-02-20',
      'tugash': '2024-03-20',
      'status': 'pending',
      'byudjet': '6,000,000',
      'sarflangan': '0',
      'korishlar': 0,
      'bosinglar': 0,
      'icon': Icons.people_rounded,
      'rang': Color(0xFFFF4081),
    },
    {
      'id': 'R007',
      'nomi': 'Milliy Taomlar Kuni',
      'turi': 'Maxsus',
      'filial': 'Barcha filiallar',
      'chegirma': '15%',
      'boshlanish': '2024-02-05',
      'tugash': '2024-02-05',
      'status': 'ended',
      'byudjet': '2,500,000',
      'sarflangan': '2,400,000',
      'korishlar': 9876,
      'bosinglar': 1876,
      'icon': Icons.restaurant_menu_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'R008',
      'nomi': 'Ertalabki Kofe',
      'turi': 'Chegirma',
      'filial': 'Mirobod Filiali',
      'chegirma': '20%',
      'boshlanish': '2024-02-01',
      'tugash': '2024-02-28',
      'status': 'active',
      'byudjet': '1,500,000',
      'sarflangan': '850,000',
      'korishlar': 4321,
      'bosinglar': 654,
      'icon': Icons.free_breakfast_rounded,
      'rang': Color(0xFFFF9800),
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
    final activeCount = _reklamalar.where((e) => e['status'] == 'active').length;
    final pendingCount = _reklamalar.where((e) => e['status'] == 'pending').length;
    final endedCount = _reklamalar.where((e) => e['status'] == 'ended').length;
    final totalBudget = _reklamalar.fold(0, (sum, item) => sum + int.parse(item['byudjet'].replaceAll(',', '')));
    final totalSpent = _reklamalar.fold(0, (sum, item) => sum + int.parse(item['sarflangan'].replaceAll(',', '')));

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
                    'Reklama',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_reklamalar.length} ta reklama',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _buildAddButton(),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatItem(Icons.play_circle_rounded, 'Faol', activeCount.toString(), AppColors.green),
              const SizedBox(width: 16),
              _buildStatItem(Icons.pending_rounded, 'Kutilmoqda', pendingCount.toString(), Colors.orange),
              const SizedBox(width: 16),
              _buildStatItem(Icons.stop_circle_rounded, 'Tugagan', endedCount.toString(), AppColors.red),
              const SizedBox(width: 16),
              _buildStatItem(Icons.account_balance_wallet_rounded, 'Byudjet', '${(totalBudget / 1000000).toStringAsFixed(1)}M', AppColors.primary),
              const SizedBox(width: 16),
              _buildStatItem(Icons.trending_up_rounded, 'Sarflangan', '${(totalSpent / 1000000).toStringAsFixed(1)}M', AppColors.blue),
            ],
          ),
          const SizedBox(height: 20),
          _buildFilterTabs(),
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
            'Yangi Reklama',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Barchasi', 'Faol', 'Kutilmoqda', 'Tugagan'];
    final counts = [
      _reklamalar.length,
      _reklamalar.where((e) => e['status'] == 'active').length,
      _reklamalar.where((e) => e['status'] == 'pending').length,
      _reklamalar.where((e) => e['status'] == 'ended').length,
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
    var filteredList = _reklamalar.where((reklama) {
      if (_selectedFilter == 1 && reklama['status'] != 'active') return false;
      if (_selectedFilter == 2 && reklama['status'] != 'pending') return false;
      if (_selectedFilter == 3 && reklama['status'] != 'ended') return false;
      return true;
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.6,
      ),
      itemCount: filteredList.length > 6 ? 6 : filteredList.length,
      itemBuilder: (context, index) {
        return _buildReklamaCard(filteredList[index], index);
      },
    );
  }

  Widget _buildReklamaCard(Map<String, dynamic> reklama, int index) {
    final bool isHovered = _hoveredIndex == index;
    final progress = int.parse(reklama['sarflangan'].replaceAll(',', '')) /
        int.parse(reklama['byudjet'].replaceAll(',', ''));

    return MouseRegion(
      onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
      onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHovered
                ? (reklama['rang'] as Color).withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: (reklama['rang'] as Color).withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (reklama['rang'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(reklama['icon'], color: reklama['rang'], size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reklama['nomi'],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        reklama['turi'],
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(reklama['status']),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoItem(Icons.location_on_rounded, reklama['filial']),
                const Spacer(),
                _buildInfoItem(Icons.discount_rounded, reklama['chegirma']),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildInfoItem(Icons.calendar_today_rounded, '${reklama['boshlanish']} - ${reklama['tugash']}'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildMetricItem(Icons.visibility_rounded, 'Ko\'rishlar', reklama['korishlar'].toString()),
                const SizedBox(width: 16),
                _buildMetricItem(Icons.mouse_rounded, 'Bosishlar', reklama['bosinglar'].toString()),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Byudjet: ${reklama['byudjet']} so\'m',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: reklama['rang'],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(reklama['rang']),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 14),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricItem(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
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
      case 'pending':
        color = Colors.orange;
        text = 'Kutilmoqda';
        break;
      case 'ended':
        color = AppColors.red;
        text = 'Tugagan';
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