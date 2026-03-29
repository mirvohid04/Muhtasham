import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class MurojaatlarWidget extends StatefulWidget {
  const MurojaatlarWidget({super.key});

  @override
  State<MurojaatlarWidget> createState() => _MurojaatlarWidgetState();
}

class _MurojaatlarWidgetState extends State<MurojaatlarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedFilter = 0;
  bool _isDisposed = false;

  final List<Map<String, dynamic>> _murojaatlar = [
    {
      'id': 'MR001',
      'mijoz': 'Akmal Karimov',
      'telefon': '+998 90 123 45 67',
      'sarlavha': 'Buyurtma kechikdi',
      'matn': 'Buyurtmam 2 soatdan beri yetib kelmadi',
      'status': 'new',
      'vaqt': '10:30',
      'sana': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'MR002',
      'mijoz': 'Zulfiya Mamatova',
      'telefon': '+998 91 234 56 78',
      'sarlavha': 'Taom sifati',
      'matn': 'Taom sovuq kelibdi, pulni qaytarib bering',
      'status': 'in_progress',
      'vaqt': '09:45',
      'sana': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'MR003',
      'mijoz': 'Bobur Tursunov',
      'telefon': '+998 93 345 67 89',
      'sarlavha': 'Menu da muammo',
      'matn': 'Menu yangilanmagan, mahsulot narxi noto\'g\'ri',
      'status': 'new',
      'vaqt': '08:20',
      'sana': '2024-01-15',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'MR004',
      'mijoz': 'Nilufar Azizova',
      'telefon': '+998 94 456 78 90',
      'sarlavha': 'Kuryer qo\'pol',
      'matn': 'Kuryer mijozga qo\'pol munosabatda bo\'ldi',
      'status': 'done',
      'vaqt': '18:30',
      'sana': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'MR005',
      'mijoz': 'Sarvar Olimov',
      'telefon': '+998 95 567 89 01',
      'sarlavha': 'Bonuslar hisoblanmadi',
      'matn': 'Buyurtma uchun bonuslar hisoblanmadi',
      'status': 'new',
      'vaqt': '15:15',
      'sana': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'MR006',
      'mijoz': 'Dilnoza Rahimova',
      'telefon': '+998 97 678 90 12',
      'sarlavha': 'To\'lov muammosi',
      'matn': 'To\'lov amalga oshdi lekin buyurtma tasdiqlanmadi',
      'status': 'in_progress',
      'vaqt': '14:20',
      'sana': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF4081),
    },
    {
      'id': 'MR007',
      'mijoz': 'Jasur Ortiqov',
      'telefon': '+998 98 789 01 23',
      'sarlavha': 'Ilova ishlamayapti',
      'matn': 'Ilova ochilmayapti, doim yuklanib qoladi',
      'status': 'new',
      'vaqt': '11:45',
      'sana': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF1BC261),
    },
    {
      'id': 'MR008',
      'mijoz': 'Laylo Ergasheva',
      'telefon': '+998 99 890 12 34',
      'sarlavha': 'Filial band',
      'matn': 'Filialga murojaat qilganimda hech kim javob bermadi',
      'status': 'done',
      'vaqt': '09:10',
      'sana': '2024-01-14',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFFF9800),
    },
    {
      'id': 'MR009',
      'mijoz': 'Shahzod Komilov',
      'telefon': '+998 90 901 23 45',
      'sarlavha': 'Menyuda mahsulot yo\'q',
      'matn': 'Menyuda bor deb ko\'rsatilgan mahsulot aslida yo\'q',
      'status': 'new',
      'vaqt': '19:30',
      'sana': '2024-01-13',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF2196F3),
    },
    {
      'id': 'MR010',
      'mijoz': 'Malika Ahmedova',
      'telefon': '+998 91 012 34 56',
      'sarlavha': 'Aksiya haqida',
      'matn': 'Aksiya shartlari tushunarli emas',
      'status': 'in_progress',
      'vaqt': '16:15',
      'sana': '2024-01-13',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFF8B5CF6),
    },
    {
      'id': 'MR011',
      'mijoz': 'Sardor Azimov',
      'telefon': '+998 93 123 45 67',
      'sarlavha': 'Buyurtma bekor qilindi',
      'matn': 'Buyurtmam bekor qilindi sababsiz',
      'status': 'new',
      'vaqt': '13:40',
      'sana': '2024-01-13',
      'avatar': Icons.person_rounded,
      'rang': Color(0xFFE53935),
    },
    {
      'id': 'MR012',
      'mijoz': 'Rustam Rustamov',
      'telefon': '+998 94 234 56 78',
      'sarlavha': 'Promokod ishlamayapti',
      'matn': 'Promokodni kiritdim, chegirma hisoblanmadi',
      'status': 'done',
      'vaqt': '12:00',
      'sana': '2024-01-13',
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
    final newCount = _murojaatlar.where((e) => e['status'] == 'new').length;
    final inProgressCount = _murojaatlar.where((e) => e['status'] == 'in_progress').length;
    final doneCount = _murojaatlar.where((e) => e['status'] == 'done').length;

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
                    'Murojaatlar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jami ${_murojaatlar.length} ta murojaat',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  _buildStatItem(Icons.mark_chat_read_rounded, 'Yangi', newCount.toString(), AppColors.primary),
                  const SizedBox(width: 16),
                  _buildStatItem(Icons.pending_actions_rounded, 'Jarayonda', inProgressCount.toString(), Colors.orange),
                  const SizedBox(width: 16),
                  _buildStatItem(Icons.check_circle_rounded, 'Yakunlangan', doneCount.toString(), AppColors.green),
                ],
              ),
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

  Widget _buildFilterTabs() {
    final filters = ['Barchasi', 'Yangi', 'Jarayonda', 'Yakunlangan'];
    final counts = [
      _murojaatlar.length,
      _murojaatlar.where((e) => e['status'] == 'new').length,
      _murojaatlar.where((e) => e['status'] == 'in_progress').length,
      _murojaatlar.where((e) => e['status'] == 'done').length,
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
    var filteredList = _murojaatlar.where((murojaat) {
      if (_selectedFilter == 1 && murojaat['status'] != 'new') return false;
      if (_selectedFilter == 2 && murojaat['status'] != 'in_progress') return false;
      if (_selectedFilter == 3 && murojaat['status'] != 'done') return false;
      return true;
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: filteredList.length > 8 ? 8 : filteredList.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildMurojaatCard(filteredList[index], index),
        );
      },
    );
  }

  Widget _buildMurojaatCard(Map<String, dynamic> murojaat, int index) {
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
                ? (murojaat['rang'] as Color).withValues(alpha: 0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isHovered
              ? [BoxShadow(color: (murojaat['rang'] as Color).withValues(alpha: 0.15), blurRadius: 12)]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (murojaat['rang'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(murojaat['avatar'], color: murojaat['rang'], size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        murojaat['mijoz'],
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
                          murojaat['id'],
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    murojaat['sarlavha'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    murojaat['matn'],
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.phone_rounded, color: AppColors.textSecondary, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        murojaat['telefon'],
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${murojaat['sana']} ${murojaat['vaqt']}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buildStatusBadge(murojaat['status']),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'new':
        color = AppColors.primary;
        text = 'Yangi';
        break;
      case 'in_progress':
        color = Colors.orange;
        text = 'Jarayonda';
        break;
      case 'done':
        color = AppColors.green;
        text = 'Yakunlangan';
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
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}