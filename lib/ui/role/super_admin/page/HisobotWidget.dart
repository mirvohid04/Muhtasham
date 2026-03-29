import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class HisobotWidget extends StatefulWidget {
  const HisobotWidget({super.key});

  @override
  State<HisobotWidget> createState() => _HisobotWidgetState();
}

class _HisobotWidgetState extends State<HisobotWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedPeriod = 0; // 0: kunlik, 1: haftalik, 2: oylik, 3: yillik
  bool _isDisposed = false;

  final List<Map<String, dynamic>> _kunlikHisobot = [
    {
      'sana': '2024-01-15',
      'buyurtmalar': 145,
      'summa': '12,450,000',
      'foyda': '2,850,000',
      'yangiMijoz': 23,
      'aktivFilial': 8,
      'topTaom': 'Toshkent Osh',
      'topFilial': 'Chilonzor',
      'reyting': 4.8,
    },
    {
      'sana': '2024-01-14',
      'buyurtmalar': 138,
      'summa': '11,890,000',
      'foyda': '2,720,000',
      'yangiMijoz': 18,
      'aktivFilial': 8,
      'topTaom': 'Lag\'mon',
      'topFilial': 'Yunusobod',
      'reyting': 4.7,
    },
    {
      'sana': '2024-01-13',
      'buyurtmalar': 152,
      'summa': '13,250,000',
      'foyda': '3,120,000',
      'yangiMijoz': 25,
      'aktivFilial': 8,
      'topTaom': 'Manti',
      'topFilial': 'Chilonzor',
      'reyting': 4.9,
    },
    {
      'sana': '2024-01-12',
      'buyurtmalar': 143,
      'summa': '12,180,000',
      'foyda': '2,890,000',
      'yangiMijoz': 21,
      'aktivFilial': 7,
      'topTaom': 'Shashlik',
      'topFilial': 'Sergeli',
      'reyting': 4.6,
    },
    {
      'sana': '2024-01-11',
      'buyurtmalar': 128,
      'summa': '10,950,000',
      'foyda': '2,450,000',
      'yangiMijoz': 15,
      'aktivFilial': 7,
      'topTaom': 'Norin',
      'topFilial': 'Yunusobod',
      'reyting': 4.5,
    },
  ];

  final List<Map<String, dynamic>> _haftalikHisobot = [
    {
      'hafta': '15-21 Yanvar',
      'buyurtmalar': 986,
      'summa': '84,750,000',
      'foyda': '19,850,000',
      'yangiMijoz': 145,
      'aktivFilial': 8,
      'topTaom': 'Toshkent Osh',
      'topFilial': 'Chilonzor',
      'reyting': 4.8,
    },
    {
      'hafta': '8-14 Yanvar',
      'buyurtmalar': 945,
      'summa': '81,230,000',
      'foyda': '18,920,000',
      'yangiMijoz': 132,
      'aktivFilial': 8,
      'topTaom': 'Lag\'mon',
      'topFilial': 'Yunusobod',
      'reyting': 4.7,
    },
    {
      'hafta': '1-7 Yanvar',
      'buyurtmalar': 1023,
      'summa': '89,450,000',
      'foyda': '21,340,000',
      'yangiMijoz': 168,
      'aktivFilial': 8,
      'topTaom': 'Manti',
      'topFilial': 'Chilonzor',
      'reyting': 4.9,
    },
  ];

  final List<Map<String, dynamic>> _oylikHisobot = [
    {
      'oy': 'Yanvar 2024',
      'buyurtmalar': 4120,
      'summa': '356,800,000',
      'foyda': '82,450,000',
      'yangiMijoz': 589,
      'aktivFilial': 8,
      'topTaom': 'Toshkent Osh',
      'topFilial': 'Chilonzor',
      'reyting': 4.8,
    },
    {
      'oy': 'Dekabr 2023',
      'buyurtmalar': 3980,
      'summa': '345,600,000',
      'foyda': '79,800,000',
      'yangiMijoz': 543,
      'aktivFilial': 8,
      'topTaom': 'Lag\'mon',
      'topFilial': 'Yunusobod',
      'reyting': 4.7,
    },
    {
      'oy': 'Noyabr 2023',
      'buyurtmalar': 3850,
      'summa': '332,400,000',
      'foyda': '76,500,000',
      'yangiMijoz': 512,
      'aktivFilial': 7,
      'topTaom': 'Manti',
      'topFilial': 'Chilonzor',
      'reyting': 4.6,
    },
  ];

  final List<Map<String, dynamic>> _yillikHisobot = [
    {
      'yil': '2024',
      'buyurtmalar': 4120,
      'summa': '356,800,000',
      'foyda': '82,450,000',
      'yangiMijoz': 589,
      'aktivFilial': 8,
      'topTaom': 'Toshkent Osh',
      'topFilial': 'Chilonzor',
      'reyting': 4.8,
    },
    {
      'yil': '2023',
      'buyurtmalar': 45230,
      'summa': '3,945,600,000',
      'foyda': '912,800,000',
      'yangiMijoz': 6543,
      'aktivFilial': 8,
      'topTaom': 'Toshkent Osh',
      'topFilial': 'Chilonzor',
      'reyting': 4.7,
    },
    {
      'yil': '2022',
      'buyurtmalar': 38940,
      'summa': '3,245,700,000',
      'foyda': '745,200,000',
      'yangiMijoz': 5432,
      'aktivFilial': 7,
      'topTaom': 'Lag\'mon',
      'topFilial': 'Yunusobod',
      'reyting': 4.6,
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

  List<Map<String, dynamic>> get _currentReport {
    switch (_selectedPeriod) {
      case 0:
        return _kunlikHisobot;
      case 1:
        return _haftalikHisobot;
      case 2:
        return _oylikHisobot;
      case 3:
        return _yillikHisobot;
      default:
        return _kunlikHisobot;
    }
  }

  Map<String, dynamic> get _totalStats {
    int totalOrders = 0;
    int totalRevenue = 0;
    int totalProfit = 0;
    int totalNewCustomers = 0;

    for (var item in _currentReport) {
      totalOrders += item['buyurtmalar'] as int;
      totalRevenue += int.parse(item['summa'].replaceAll(',', ''));
      totalProfit += int.parse(item['foyda'].replaceAll(',', ''));
      totalNewCustomers += item['yangiMijoz'] as int;
    }

    return {
      'buyurtmalar': totalOrders,
      'summa': totalRevenue.toString(),
      'foyda': totalProfit.toString(),
      'yangiMijoz': totalNewCustomers,
    };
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
    final total = _totalStats;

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
                    'Hisobot',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Umumiy statistika va tahlillar',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _buildPeriodSelector(),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildTotalStatItem(
                Icons.receipt_rounded,
                'Jami Buyurtmalar',
                total['buyurtmalar'].toString(),
                AppColors.primary,
              ),
              const SizedBox(width: 16),
              _buildTotalStatItem(
                Icons.monetization_on_rounded,
                'Jami Daromad',
                '${(total['summa'] as String)} so\'m',
                AppColors.green,
              ),
              const SizedBox(width: 16),
              _buildTotalStatItem(
                Icons.trending_up_rounded,
                'Jami Foyda',
                '${(total['foyda'] as String)} so\'m',
                AppColors.blue,
              ),
              const SizedBox(width: 16),
              _buildTotalStatItem(
                Icons.person_add_rounded,
                'Yangi Mijozlar',
                total['yangiMijoz'].toString(),
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    final periods = ['Kunlik', 'Haftalik', 'Oylik', 'Yillik'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(periods.length, (index) {
          final isSelected = _selectedPeriod == index;
          return GestureDetector(
            onTap: () => _safeSetState(() => _selectedPeriod = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                periods[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTotalStatItem(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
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

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grafiklar (mock)
          _buildCharts(),
          const SizedBox(height: 24),

          // Filiallar reytingi
          _buildBranchRatings(),
          const SizedBox(height: 24),

          // Top taomlar
          _buildTopFoods(),
          const SizedBox(height: 24),

          // Hisobot jadvali
          _buildReportTable(),
        ],
      ),
    );
  }

  Widget _buildCharts() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Buyurtmalar statistikasi',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildChartBar('Dush', 80),
              _buildChartBar('Sesh', 65),
              _buildChartBar('Chor', 90),
              _buildChartBar('Pay', 75),
              _buildChartBar('Jum', 85),
              _buildChartBar('Shan', 70),
              _buildChartBar('Yak', 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(String day, double percentage) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 120,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: 20,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Container(
                  width: 20,
                  height: percentage * 1.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primary.withBlue(200)],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            day,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchRatings() {
    final branches = [
      {'name': 'Chilonzor', 'reyting': 4.8, 'buyurtma': 1243, 'foyda': '45.2M'},
      {'name': 'Yunusobod', 'reyting': 4.7, 'buyurtma': 1123, 'foyda': '42.1M'},
      {'name': 'Shayxontoxur', 'reyting': 4.6, 'buyurtma': 987, 'foyda': '38.5M'},
      {'name': 'Sergeli', 'reyting': 4.5, 'buyurtma': 876, 'foyda': '34.8M'},
      {'name': 'Mirobod', 'reyting': 4.4, 'buyurtma': 765, 'foyda': '31.2M'},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filiallar reytingi',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(branches.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: index == 0 ? AppColors.primary : AppColors.border.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index == 0 ? Colors.white : AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      branches[index]['name'] as String,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Row(
                      children: [
                        Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          branches[index]['reyting'].toString(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${branches[index]['buyurtma']} ta',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      branches[index]['foyda'] as String,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopFoods() {
    final foods = [
      {'name': 'Toshkent Osh', 'sotuv': 1243, 'summa': '108.2M'},
      {'name': 'Lag\'mon', 'sotuv': 987, 'summa': '44.4M'},
      {'name': 'Manti', 'sotuv': 876, 'summa': '65.7M'},
      {'name': 'Shashlik', 'sotuv': 765, 'summa': '114.8M'},
      {'name': 'Somsa', 'sotuv': 654, 'summa': '7.8M'},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top taomlar',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(foods.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      foods[index]['name'] as String,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${foods[index]['sotuv']} ta',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      foods[index]['summa'] as String,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReportTable() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Batafsil hisobot',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),

          // Table header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildHeaderCell(_selectedPeriod == 0 ? 'SANA' :
                _selectedPeriod == 1 ? 'HAFTA' :
                _selectedPeriod == 2 ? 'OY' : 'YIL', flex: 2),
                _buildHeaderCell('BUYURTMALAR', flex: 1),
                _buildHeaderCell('SUMMA', flex: 2),
                _buildHeaderCell('FOYDA', flex: 2),
                _buildHeaderCell('YANGI MIJOZ', flex: 1),
                _buildHeaderCell('REYTING', flex: 1),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Table rows
          ...List.generate(_currentReport.length, (index) {
            final item = _currentReport[index];
            final isHovered = _hoveredIndex == index;

            return MouseRegion(
              onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
              onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isHovered ? AppColors.primaryLight : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        _selectedPeriod == 0 ? item['sana'] :
                        _selectedPeriod == 1 ? item['hafta'] :
                        _selectedPeriod == 2 ? item['oy'] : item['yil'],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        item['buyurtmalar'].toString(),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['summa'],
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['foyda'],
                        style: const TextStyle(
                          color: AppColors.blue,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        item['yangiMijoz'].toString(),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Row(
                        children: [
                          Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            item['reyting'].toString(),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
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
        ),
      ),
    );
  }
}