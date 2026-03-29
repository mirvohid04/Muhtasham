import 'package:flutter/material.dart';
import '../../../../const/colors/app_color.dart';

class SozlamalarWidget extends StatefulWidget {
  const SozlamalarWidget({super.key});

  @override
  State<SozlamalarWidget> createState() => _SozlamalarWidgetState();
}

class _SozlamalarWidgetState extends State<SozlamalarWidget> with WidgetsBindingObserver {
  int _hoveredIndex = -1;
  int _selectedMenu = 0;
  bool _isDisposed = false;
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _autoConfirmEnabled = true;
  String _selectedLanguage = 'O\'zbek';
  String _selectedCurrency = 'UZS';
  String _selectedTimeZone = 'Toshkent (GMT+5)';

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.person_rounded, 'title': 'Profil', 'count': null},
    {'icon': Icons.notifications_rounded, 'title': 'Bildirishnomalar', 'count': '3'},
    {'icon': Icons.security_rounded, 'title': 'Xavfsizlik', 'count': null},
    {'icon': Icons.payment_rounded, 'title': 'To\'lov', 'count': null},
    {'icon': Icons.language_rounded, 'title': 'Til va Mintaqa', 'count': null},
    {'icon': Icons.color_lens_rounded, 'title': 'Mavzu', 'count': null},
    {'icon': Icons.notifications_active_rounded, 'title': 'Bildirishnoma sozlamalari', 'count': null},
    {'icon': Icons.privacy_tip_rounded, 'title': 'Maxfiylik', 'count': null},
    {'icon': Icons.help_rounded, 'title': 'Yordam', 'count': null},
    {'icon': Icons.info_rounded, 'title': 'Ilova haqida', 'count': 'v1.0.0'},
  ];

  final List<Map<String, dynamic>> _languages = [
    {'code': 'uz', 'name': 'O\'zbek', 'flag': '🇺🇿'},
    {'code': 'ru', 'name': 'Русский', 'flag': '🇷🇺'},
    {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
    {'code': 'ko', 'name': '한국어', 'flag': '🇰🇷'},
  ];

  final List<Map<String, dynamic>> _currencies = [
    {'code': 'UZS', 'name': 'So\'m', 'symbol': 'so\'m'},
    {'code': 'USD', 'name': 'Dollar', 'symbol': '\$'},
    {'code': 'RUB', 'name': 'Rubl', 'symbol': '₽'},
  ];

  final List<Map<String, dynamic>> _timeZones = [
    {'code': 'TST', 'name': 'Toshkent (GMT+5)', 'offset': '+5'},
    {'code': 'MSC', 'name': 'Moskva (GMT+3)', 'offset': '+3'},
    {'code': 'DXB', 'name': 'Dubai (GMT+4)', 'offset': '+4'},
    {'code': 'IST', 'name': 'Istanbul (GMT+3)', 'offset': '+3'},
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
    return Row(
      children: [
        // Chap menu - Sozlamalar navigatsiyasi
        Container(
          width: 280,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            children: [
              _buildMenuHeader(),
              Expanded(
                child: _buildMenuList(),
              ),
            ],
          ),
        ),

        // O'ng qism - Sozlamalar mazmuni
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildMenuHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sozlamalar',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tizim sozlamalarini boshqarish',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _menuItems.length,
      itemBuilder: (context, index) {
        final item = _menuItems[index];
        final isSelected = _selectedMenu == index;
        final bool isHovered = _hoveredIndex == index;

        return MouseRegion(
          onEnter: (_) => _safeSetState(() => _hoveredIndex = index),
          onExit: (_) => _safeSetState(() => _hoveredIndex = -1),
          child: GestureDetector(
            onTap: () => _safeSetState(() => _selectedMenu = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryLight
                    : isHovered
                    ? AppColors.border.withValues(alpha: 0.5)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    item['icon'],
                    size: 22,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item['title'],
                      style: TextStyle(
                        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (item['count'] != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item['count'],
                        style: TextStyle(
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Widget _buildContent() {
    switch (_selectedMenu) {
      case 0:
        return _buildProfilSettings();
      case 1:
        return _buildNotificationSettings();
      case 2:
        return _buildSecuritySettings();
      case 3:
        return _buildPaymentSettings();
      case 4:
        return _buildLanguageSettings();
      case 5:
        return _buildThemeSettings();
      case 6:
        return _buildNotificationPreferences();
      case 7:
        return _buildPrivacySettings();
      case 8:
        return _buildHelpSettings();
      case 9:
        return _buildAboutSettings();
      default:
        return _buildProfilSettings();
    }
  }

  // 1. Profil Sozlamalari
  Widget _buildProfilSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profil Sozlamalari',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Shaxsiy ma\'lumotlaringizni boshqaring',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          // Avatar qismi
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primary.withBlue(180)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Shodiyev Mirvohid',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Super Admin',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildOutlineButton('Rasmni o\'zgartirish'),
                          const SizedBox(width: 12),
                          _buildOutlineButton('Rasmni o\'chirish', color: AppColors.red),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Shaxsiy ma'lumotlar
          _buildSettingsSection(
            'Shaxsiy ma\'lumotlar',
            [
              _buildTextField('Ism', 'Shodiyev'),
              _buildTextField('Familiya', 'Mirvohid'),
              _buildTextField('Telefon', '+998 90 123 45 67'),
              _buildTextField('Email', 'mirvohid@mail.com'),
            ],
          ),
          const SizedBox(height: 20),

          // Saqlash tugmasi
          _buildSaveButton(),
        ],
      ),
    );
  }

  // 2. Bildirishnomalar Sozlamalari
  Widget _buildNotificationSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bildirishnomalar',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bildirishnoma sozlamalarini boshqaring',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Umumiy bildirishnomalar',
            [
              _buildSwitchTile(
                'Barcha bildirishnomalar',
                'Barcha bildirishnomalarni yoqish/o\'chirish',
                _notificationsEnabled,
                    (value) => _safeSetState(() => _notificationsEnabled = value),
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Ovozli bildirishnomalar',
                'Yangi bildirishnomalarda ovoz chiqarish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Tebranish',
                'Yangi bildirishnomalarda tebranish',
                true,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Qaysi bildirishnomalarni olish',
            [
              _buildSwitchTile(
                'Yangi buyurtmalar',
                'Yangi buyurtma kelganda bildirish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Buyurtma holati o\'zgarishi',
                'Buyurtma holati o\'zgarganda bildirish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Yangi adminlar',
                'Yangi admin qo\'shilganda bildirish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Kuryer holati',
                'Kuryer holati o\'zgarganda bildirish',
                false,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Bildirishnoma vaqti',
            [
              _buildDropdownTile(
                'Kunlik bildirishnoma vaqti',
                '09:00',
                ['09:00', '12:00', '15:00', '18:00'],
              ),
              _buildDivider(),
              _buildDropdownTile(
                'Haftalik hisobot vaqti',
                'Dushanba 09:00',
                ['Dushanba 09:00', 'Juma 09:00'],
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 3. Xavfsizlik Sozlamalari
  Widget _buildSecuritySettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Xavfsizlik',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Hisobingiz xavfsizligini ta\'minlang',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Parol',
            [
              _buildTextField('Joriy parol', '********', isPassword: true),
              _buildTextField('Yangi parol', '', isPassword: true),
              _buildTextField('Yangi parolni takrorlang', '', isPassword: true),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Ikki bosqichli autentifikatsiya',
            [
              _buildSwitchTile(
                'Ikki bosqichli autentifikatsiya',
                'SMS yoki Google Authenticator orqali tasdiqlash',
                false,
                    (value) {},
              ),
              _buildDivider(),
              _buildInfoTile(
                'Telefon raqam',
                '+998 90 123 45 67',
                Icons.phone_rounded,
              ),
              _buildDivider(),
              _buildInfoTile(
                'Email',
                'mirvohid@mail.com',
                Icons.email_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Seanslar',
            [
              _buildInfoTile(
                'Joriy seans',
                'Chrome - Toshkent, UZ',
                Icons.laptop_rounded,
                status: 'Faol',
              ),
              _buildDivider(),
              _buildInfoTile(
                'Oxirgi seans',
                'iPhone 13 - Toshkent, UZ',
                Icons.phone_iphone_rounded,
                status: '2 kun oldin',
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Xavfsizlik tarixi',
            [
              _buildLogTile(
                'Parol o\'zgartirildi',
                '2024-01-15 10:30',
                Icons.lock_rounded,
              ),
              _buildDivider(),
              _buildLogTile(
                'Yangi qurilmadan kirish',
                '2024-01-14 18:45',
                Icons.phone_android_rounded,
              ),
              _buildDivider(),
              _buildLogTile(
                'Email tasdiqlandi',
                '2024-01-10 09:20',
                Icons.email_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 4. To'lov Sozlamalari
  Widget _buildPaymentSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'To\'lov Sozlamalari',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'To\'lov ma\'lumotlarini boshqaring',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Valyuta va pul birligi',
            [
              _buildDropdownTile(
                'Asosiy valyuta',
                _selectedCurrency,
                _currencies.map((e) => e['name'] as String).toList(),
                onChanged: (value) {
                  final selected = _currencies.firstWhere((e) => e['name'] == value);
                  _safeSetState(() => _selectedCurrency = selected['code']);
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'To\'lov usullari',
            [
              _buildSwitchTile(
                'Naqd pul',
                'Mijoz naqd pulda to\'lashi mumkin',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Plastik karta',
                'UzCard, Humo, Visa, Mastercard',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Click',
                'Click orqali to\'lov',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Payme',
                'Payme orqali to\'lov',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Uzum Bank',
                'Uzum Bank orqali to\'lov',
                false,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Kassa',
            [
              _buildInfoTile(
                'Joriy balans',
                '12,450,000 so\'m',
                Icons.account_balance_wallet_rounded,
                status: 'So\'nggi to\'lov: 15.01.2024',
              ),
              _buildDivider(),
              _buildInfoTile(
                'Kunlik daromad',
                '1,230,000 so\'m',
                Icons.trending_up_rounded,
                status: '+12% kecha',
              ),
              _buildDivider(),
              _buildInfoTile(
                'Oylik daromad',
                '45,670,000 so\'m',
                Icons.calendar_month_rounded,
                status: '+8% o\'tgan oy',
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 5. Til va Mintaqa Sozlamalari
  Widget _buildLanguageSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Til va Mintaqa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Til va mintaqa sozlamalarini boshqaring',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Til',
            [
              ..._languages.map((lang) => Column(
                children: [
                  _buildRadioTile(
                    '${lang['flag']} ${lang['name']}',
                    lang['name'] == _selectedLanguage,
                        () => _safeSetState(() => _selectedLanguage = lang['name']),
                  ),
                  if (lang != _languages.last) _buildDivider(),
                ],
              )).toList(),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Valyuta',
            [
              ..._currencies.map((currency) => Column(
                children: [
                  _buildRadioTile(
                    '${currency['name']} (${currency['symbol']})',
                    currency['code'] == _selectedCurrency,
                        () => _safeSetState(() => _selectedCurrency = currency['code']),
                  ),
                  if (currency != _currencies.last) _buildDivider(),
                ],
              )).toList(),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Vaqt mintaqasi',
            [
              ..._timeZones.map((tz) => Column(
                children: [
                  _buildRadioTile(
                    tz['name'],
                    tz['name'] == _selectedTimeZone,
                        () => _safeSetState(() => _selectedTimeZone = tz['name']),
                  ),
                  if (tz != _timeZones.last) _buildDivider(),
                ],
              )).toList(),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Sana va vaqt formati',
            [
              _buildRadioTile(
                'DD.MM.YYYY (24 soat)',
                true,
                    () {},
              ),
              _buildDivider(),
              _buildRadioTile(
                'MM/DD/YYYY (12 soat)',
                false,
                    () {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 6. Mavzu Sozlamalari
  Widget _buildThemeSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mavzu',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ilova ko\'rinishini sozlang',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Asosiy mavzu',
            [
              _buildSwitchTile(
                'Tungi rejim',
                'Ilovani qorong\'i ko\'rinishda ishlatish',
                _darkModeEnabled,
                    (value) => _safeSetState(() => _darkModeEnabled = value),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Ranglar sxemasi',
            [
              _buildColorTile('Asosiy rang', AppColors.primary, () {}),
              _buildDivider(),
              _buildColorTile('Fon rangi', AppColors.bg, () {}),
              _buildDivider(),
              _buildColorTile('Karta rangi', AppColors.card, () {}),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Matn o\'lchami',
            [
              _buildSliderTile(
                'Matn o\'lchami',
                1.0,
                0.8,
                1.2,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Animatsiyalar',
            [
              _buildSwitchTile(
                'Animatsiyalarni yoqish',
                'Ilova animatsiyalarini yoqish/o\'chirish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Silliq o\'tishlar',
                'Sahifalar orasida silliq o\'tish',
                true,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 7. Bildirishnoma afzalliklari
  Widget _buildNotificationPreferences() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bildirishnoma afzalliklari',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Qanday bildirishnomalarni olishni tanlang',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Elektron pochta',
            [
              _buildSwitchTile(
                'Elektron pochta orqali',
                'Muhim bildirishnomalarni email orqali olish',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildTextField('Email manzil', 'mirvohid@mail.com'),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'SMS',
            [
              _buildSwitchTile(
                'SMS orqali',
                'Muhim bildirishnomalarni SMS orqali olish',
                false,
                    (value) {},
              ),
              _buildDivider(),
              _buildTextField('Telefon raqam', '+998 90 123 45 67'),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Telegram',
            [
              _buildSwitchTile(
                'Telegram orqali',
                'Telegram bot orqali bildirishnomalar',
                false,
                    (value) {},
              ),
              _buildDivider(),
              _buildInfoTile(
                'Telegram ID',
                '@mirvohid_admin',
                Icons.telegram,
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 8. Maxfiylik Sozlamalari
  Widget _buildPrivacySettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Maxfiylik',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Maxfiylik sozlamalarini boshqaring',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Profil maxfiyligi',
            [
              _buildSwitchTile(
                'Profilni hammaga ko\'rsatish',
                'Profil ma\'lumotlaringiz hammaga ochiq',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Telefon raqamni yashirish',
                'Telefon raqamingizni boshqa foydalanuvchilardan yashirish',
                false,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Email manzilni yashirish',
                'Email manzilingizni boshqa foydalanuvchilardan yashirish',
                false,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Ma\'lumotlar',
            [
              _buildSwitchTile(
                'Ma\'lumotlarni saqlash',
                'Faoliyat tarixini saqlash',
                true,
                    (value) {},
              ),
              _buildDivider(),
              _buildSwitchTile(
                'Analitika',
                'Analitika ma\'lumotlarini yuborish',
                true,
                    (value) {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Hisobni o\'chirish',
            [
              _buildDangerButton('Hisobni o\'chirish'),
              const SizedBox(height: 8),
              const Text(
                'Hisobingizni o\'chirsangiz, barcha ma\'lumotlaringiz butunlay o\'chib ketadi',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // 9. Yordam
  Widget _buildHelpSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Yordam',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Savol va muammolar uchun',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),

          _buildSettingsSection(
            'Tez-tez so\'raladigan savollar',
            [
              _buildHelpTile(
                'Qanday qilib yangi admin qo\'shish mumkin?',
                'Adminlar bo\'limiga o\'ting va "Yangi admin" tugmasini bosing',
              ),
              _buildDivider(),
              _buildHelpTile(
                'Buyurtma holatini qanday o\'zgartirish mumkin?',
                'Buyurtmalar ro\'yxatida kerakli buyurtmani topib, holatini o\'zgartiring',
              ),
              _buildDivider(),
              _buildHelpTile(
                'Kuryerni qanday tayinlash mumkin?',
                'Buyurtma tafsilotlarida "Kuryer tayinlash" tugmasini bosing',
              ),
              _buildDivider(),
              _buildHelpTile(
                'Hisobotlarni qanday ko\'rish mumkin?',
                'Hisobot bo\'limiga o\'ting va kerakli davrni tanlang',
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Bog\'lanish',
            [
              _buildContactTile(Icons.support_agent_rounded, 'Texnik yordam', '+998 71 200 11 22'),
              _buildDivider(),
              _buildContactTile(Icons.email_rounded, 'Email', 'support@muhtasham.uz'),
              _buildDivider(),
              _buildContactTile(Icons.telegram, 'Telegram', '@muhtasham_support'),
            ],
          ),
          const SizedBox(height: 20),

          _buildSettingsSection(
            'Qo\'llanma',
            [
              _buildGuideTile('Foydalanuvchi qo\'llanmasi', 'PDF', Icons.picture_as_pdf_rounded),
              _buildDivider(),
              _buildGuideTile('Video qo\'llanma', 'Video', Icons.ondemand_video_rounded),
            ],
          ),
        ],
      ),
    );
  }

  // 10. Ilova haqida
  Widget _buildAboutSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withBlue(180)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: Colors.white,
              size: 60,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Muhtasham Food',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Super Admin Panel',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 40),

          _buildAboutCard(
            'Versiya',
            '1.0.0',
            Icons.info_rounded,
          ),
          const SizedBox(height: 12),
          _buildAboutCard(
            'Oxirgi yangilanish',
            '2024-01-15',
            Icons.update_rounded,
          ),
          const SizedBox(height: 12),
          _buildAboutCard(
            'Platforma',
            'Flutter Web',
            Icons.language_rounded,
          ),
          const SizedBox(height: 12),
          _buildAboutCard(
            'Dasturchi',
            'Shodiyev Mirvohid',
            Icons.code_rounded,
          ),
          const SizedBox(height: 40),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  '© 2024 Muhtasham Food',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Barcha huquqlar himoyalangan',
                  style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widgets
  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              obscureText: isPassword,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
              ),
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile(String title, String value, List<String> items, {Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: value,
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                );
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null && onChanged != null) {
                  onChanged(newValue);
                }
              },
              underline: const SizedBox(),
              icon: Icon(Icons.arrow_drop_down_rounded, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon, {String? status}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLogTile(String title, String time, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  time,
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
    );
  }

  Widget _buildRadioTile(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorTile(String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _buildSliderTile(String label, double value, double min, double max, Function(double) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.border,
          ),
        ],
      ),
    );
  }

  Widget _buildHelpTile(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              answer,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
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

  Widget _buildGuideTile(String title, String type, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  type,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.download_rounded, color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildAboutCard(String title, String value, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlineButton(String text, {Color color = AppColors.primary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDangerButton(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.red,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withBlue(180)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'Saqlash',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Divider(color: AppColors.border, height: 1),
    );
  }
}