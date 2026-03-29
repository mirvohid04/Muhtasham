import 'package:flutter/material.dart';

import '../../../../const/colors/app_color.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({super.key});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> with WidgetsBindingObserver {
  int _hoveredStatIndex = -1;
  int _hoveredTableIndex = -1;
  bool _isDisposed = false;

  final List<Map<String, dynamic>> _statCards = [
    {
      'label': 'Jami Restoranlar',
      'value': '12',
      'delta': '+2 bu oy',
      'icon': Icons.storefront_rounded,
      'accent': AppColors.primary,
      'progress': 0.6,
    },
    {
      'label': 'Jami Adminlar',
      'value': '8',
      'delta': '+1 yangi',
      'icon': Icons.manage_accounts_rounded,
      'accent': AppColors.blue,
      'progress': 0.45,
    },
    {
      'label': 'Faol Kuryerlar',
      'value': '25',
      'delta': '18 online',
      'icon': Icons.delivery_dining_rounded,
      'accent': AppColors.primary,
      'progress': 0.72,
    },
    {
      'label': "Bugungi Buyurtma",
      'value': '143',
      'delta': '↑ 12% kecha',
      'icon': Icons.receipt_long_rounded,
      'accent': AppColors.purple,
      'progress': 0.85,
    },
    {
      'label': "Oylik Savdo",
      'value': '45.0M',
      'delta': '↑ 8% o\'tgan oy',
      'icon': Icons.trending_up_rounded,
      'accent': AppColors.primary,
      'progress': 0.68,
    },
    {
      'label': "Aktiv Reklama",
      'value': '4',
      'delta': '2 tugayapti',
      'icon': Icons.campaign_rounded,
      'accent': AppColors.red,
      'progress': 0.3,
    },
  ];

  final List<Map<String, dynamic>> _orders = [
    {
      'id': '#00143',
      'customer': 'Alisher Karimov',
      'food': 'Toshkent Osh',
      'price': '87,000',
      'status': 'Yetkazildi',
      'statusColor': const Color(0xFF1BC261),
    },
    {
      'id': '#00144',
      'customer': 'Malika Ahmedova',
      'food': 'Lag\'mon',
      'price': '45,000',
      'status': 'Qabul qilindi',
      'statusColor': const Color(0xFF2196F3),
    },
    {
      'id': '#00145',
      'customer': 'Sardor Azimov',
      'food': 'MaxWay',
      'price': '120,000',
      'status': 'Tayyorlanmoqda',
      'statusColor': const Color(0xFFFF9800),
    },
    {
      'id': '#00146',
      'customer': 'Jasur Ortiqov',
      'food': 'Somsa',
      'price': '12,000',
      'status': 'Yo\'lda',
      'statusColor': const Color(0xFFFFC107),
    },
    {
      'id': '#00147',
      'customer': 'Laylo Ergasheva',
      'food': 'Barak',
      'price': '35,000',
      'status': 'Bekor qilindi',
      'statusColor': const Color(0xFFE53935),
    },
    {
      'id': '#00148',
      'customer': 'Alisher Karimov',
      'food': 'Toshkent Osh',
      'price': '87,000',
      'status': 'Yetkazildi',
      'statusColor': const Color(0xFF1BC261),
    },
    {
      'id': '#00149',
      'customer': 'Malika Ahmedova',
      'food': 'Lag\'mon',
      'price': '45,000',
      'status': 'Qabul qilindi',
      'statusColor': const Color(0xFF2196F3),
    },
    {
      'id': '#00150',
      'customer': 'Sardor Azimov',
      'food': 'MaxWay',
      'price': '120,000',
      'status': 'Tayyorlanmoqda',
      'statusColor': const Color(0xFFFF9800),
    },
    {
      'id': '#00151',
      'customer': 'Jasur Ortiqov',
      'food': 'Somsa',
      'price': '12,000',
      'status': 'Yo\'lda',
      'statusColor': const Color(0xFFFFC107),
    },
    {
      'id': '#00152',
      'customer': 'Laylo Ergasheva',
      'food': 'Barak',
      'price': '35,000',
      'status': 'Bekor qilindi',
      'statusColor': const Color(0xFFE53935),
    },
    {
      'id': '#00153',
      'customer': 'Alisher Karimov',
      'food': 'Toshkent Osh',
      'price': '87,000',
      'status': 'Yetkazildi',
      'statusColor': const Color(0xFF1BC261),
    },
    {
      'id': '#00154',
      'customer': 'Malika Ahmedova',
      'food': 'Lag\'mon',
      'price': '45,000',
      'status': 'Qabul qilindi',
      'statusColor': const Color(0xFF2196F3),
    },
    {
      'id': '#00155',
      'customer': 'Sardor Azimov',
      'food': 'MaxWay',
      'price': '120,000',
      'status': 'Tayyorlanmoqda',
      'statusColor': const Color(0xFFFF9800),
    },
    {
      'id': '#00156',
      'customer': 'Jasur Ortiqov',
      'food': 'Somsa',
      'price': '12,000',
      'status': 'Yo\'lda',
      'statusColor': const Color(0xFFFFC107),
    },
    {
      'id': '#00157',
      'customer': 'Laylo Ergasheva',
      'food': 'Barak',
      'price': '35,000',
      'status': 'Bekor qilindi',
      'statusColor': const Color(0xFFE53935),
    },
  ];

  final List<Map<String, dynamic>> _activities =  [
    {
      'icon': Icons.person_add_rounded,
      'color': const Color(0xFF1BC261),
      'title': 'Yangi Admin qo\'shildi',
      'sub': 'Jasur Toshmatov — Qara Express',
      'time': '5 daq oldin',
    },
    {
      'icon': Icons.no_meals_rounded,
      'color': const Color(0xFF1BC261),
      'title': 'Taom yangilandi',
      'sub': 'Osh narxi o\'zgartirildi — 35,000 so\'m',
      'time': '18 daq oldin',
    },
    {
      'icon': Icons.campaign_rounded,
      'color': const Color(0xff8B5CF6),
      'title': 'Reklama boshlandi',
      'sub': 'Ramazon aksiyasi — 7 kun',
      'time': '1 soat oldin',
    },
    {
      'icon': Icons.warning_amber_rounded,
      'color': const Color(0xffEF4444),
      'title': 'Restoran yopildi',
      'sub': 'Qara Premium — texnik sabab',
      'time': '2 soat oldin',
    },
    {
      'icon': Icons.person_add_rounded,
      'color': const Color(0xFF1BC261),
      'title': 'Yangi Admin qo\'shildi',
      'sub': 'Jasur Toshmatov — Qara Express',
      'time': '5 daq oldin',
    },
    {
      'icon': Icons.no_meals_rounded,
      'color': const Color(0xFF1BC261),
      'title': 'Taom yangilandi',
      'sub': 'Osh narxi o\'zgartirildi — 35,000 so\'m',
      'time': '18 daq oldin',
    },
    {
      'icon': Icons.campaign_rounded,
      'color': const Color(0xff8B5CF6),
      'title': 'Reklama boshlandi',
      'sub': 'Ramazon aksiyasi — 7 kun',
      'time': '1 soat oldin',
    },
    {
      'icon': Icons.warning_amber_rounded,
      'color': const Color(0xffEF4444),
      'title': 'Restoran yopildi',
      'sub': 'Qara Premium — texnik sabab',
      'time': '2 soat oldin',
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
    if (!_isDisposed && mounted) {
      setState(fn);
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size=MediaQuery.of(context).size;
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildTopBar(),
          _buildDashboardContent(),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    Size size=MediaQuery.of(context).size;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [

              SizedBox(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.7,
                  ),
                  itemCount: _statCards.length,
                  itemBuilder: (context, index) {
                    final card = _statCards[index];
                    return MouseRegion(
                      onEnter: (_) => _safeSetState(() {
                        _hoveredStatIndex = index;
                      }),
                      onExit: (_) => _safeSetState(() {
                        _hoveredStatIndex = -1;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _hoveredStatIndex == index
                                ? (card['accent'] as Color).withValues(alpha: 0.3)
                                : AppColors.border,
                            width: 1.5,
                          ),
                          boxShadow: _hoveredStatIndex == index
                              ? [
                            BoxShadow(
                              color: (card['accent'] as Color).withValues(alpha: 0.15),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ]
                              : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: (card['accent'] as Color).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(card['icon'], color: card['accent'], size: 22),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (card['accent'] as Color).withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    card['delta'],
                                    style: TextStyle(
                                      color: card['accent'],
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              card['value'],
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card['label'],
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: card['progress'],
                                backgroundColor: AppColors.border,
                                valueColor: AlwaysStoppedAnimation(card['accent']),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: double.infinity,
                height: size.width*(108/271),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20)


                ),
                child: Center(
                  child: Text("Tez kunda yangilik!",style: TextStyle(
                    fontSize: 28,color: Colors.grey.shade800,fontWeight: FontWeight.w700
                  ),),
                ),
              ),

            ],
          ),
          const SizedBox(height: 28),
          _buildRecentOrders(),
          const SizedBox(height: 20),
          _buildActivityRow(),
        ],
      ),
    );
  }

  Widget _buildRecentOrders() {
    final displayOrders = _orders.length > 10
        ? _orders.sublist(_orders.length - 10)
        : _orders;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'So\'nggi Buyurtmalar',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: const Text(
                  'Barchasini ko\'rish',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: const [
                Expanded(flex: 2, child: Text("ID", style: _headerStyle)),
                Expanded(flex: 3, child: Text("MIJOZ", style: _headerStyle)),
                Expanded(flex: 3, child: Text("TAOM", style: _headerStyle)),
                Expanded(flex: 2, child: Text("NARX", style: _headerStyle)),
                Expanded(flex: 2, child: Text("HOLAT", style: _headerStyle)),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayOrders.length,
            itemBuilder: (context, index) {
              return MouseRegion(
                onEnter: (_) => _safeSetState(() {
                  _hoveredTableIndex = index;
                }),
                onExit: (_) => _safeSetState(() {
                  _hoveredTableIndex = -1;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  decoration: BoxDecoration(
                    color: _hoveredTableIndex == index
                        ? AppColors.border.withValues(alpha: 0.3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          displayOrders[index]['id'],
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          displayOrders[index]['customer'],
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          displayOrders[index]['food'],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${displayOrders[index]['price']} so\'m',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (displayOrders[index]['statusColor'] as Color).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            displayOrders[index]['status'],
                            style: TextStyle(
                              color: displayOrders[index]['statusColor'],
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_orders.length > 10)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Yana ${_orders.length - 10} ta buyurtma bor',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static const _headerStyle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );

  Widget _buildActivityRow() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'So\'nggi Faoliyatlar',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _activities.length > 6 ? 6 : _activities.length,
              itemBuilder: (context, index) {
                final activity = _activities[index];
                return Container(
                  width: 300,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : 16,
                    right: index == (_activities.length > 6 ? 5 : _activities.length - 1) ? 0 : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (activity['color'] as Color).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(activity['icon'], color: activity['color'], size: 18),
                            ),
                            const Spacer(),
                            Text(
                              activity['time'],
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          activity['title'],
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activity['sub'],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const Text(
                'Umumiy ko\'rinish',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 240,
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(
                  'Qidirish...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withBlue(180)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}