import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhtasham_food/ui/role/admin/widget/ProfilIconWidget.dart';
import '../../../../const/colors/app_color.dart';

class OrdersManagement extends StatefulWidget {
  const OrdersManagement({super.key});

  @override
  State<OrdersManagement> createState() => _OrdersManagementState();
}

class _OrdersManagementState extends State<OrdersManagement>
    with SingleTickerProviderStateMixin {

  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final TextEditingController _searchController = TextEditingController();


  List<Order> orders = [
    Order(
      id: 'ORD-001',
      customerName: 'Anvar Karimov',
      customerPhone: '+998 90 123 45 67',
      address: 'Chilonzor 9-kvartal, 12-uy',
      amount: 128000,
      items: ['Margherita Pizza', 'Coca-Cola 0.5L'],
      status: OrderStatusType.PENDING,
      orderTime: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    Order(
      id: 'ORD-002',
      customerName: 'Dilnoza Abdurahimova',
      customerPhone: '+998 93 234 56 78',
      address: 'Yunusobod 14-mavze, 5-uy',
      amount: 245000,
      items: ['Sushi Set', 'Green Tea', 'Miso Soup'],
      status: OrderStatusType.PREPARING,
      orderTime: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Order(
      id: 'ORD-003',
      customerName: 'Jasur Rahimov',
      customerPhone: '+998 94 345 67 89',
      address: 'Sergeli 3-mavze, 45-uy',
      amount: 89000,
      items: ['Cheeseburger', 'French Fries', 'Fanta'],
      status: OrderStatusType.READY_TO_PICKUP,
      orderTime: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Order(
      id: 'ORD-004',
      customerName: 'Gulnara Toshmatova',
      customerPhone: '+998 91 456 78 90',
      address: 'Mirobod 2-tor ko\'cha, 8-uy',
      amount: 567000,
      items: ['Beef Steak', 'Red Wine', 'Caesar Salad'],
      status: OrderStatusType.ACCEPTED,
      orderTime: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    Order(
      id: 'ORD-005',
      customerName: 'Sherzod Aliyev',
      customerPhone: '+998 97 567 89 01',
      address: 'Olmazor 7-mavze, 23-uy',
      amount: 176000,
      items: ['Chicken Wings', 'Pepsi 1L', 'Onion Rings'],
      status: OrderStatusType.ON_THE_WAY,
      orderTime: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    Order(
      id: 'ORD-006',
      customerName: 'Madina Azimova',
      customerPhone: '+998 90 678 90 12',
      address: 'Yakkasaroy 4-tor ko\'cha, 15-uy',
      amount: 95000,
      items: ['Cesar Roll', 'Americano Coffee'],
      status: OrderStatusType.PENDING,
      orderTime: DateTime.now().subtract(const Duration(hours: 30)),
    ),
    Order(
      id: 'ORD-007',
      customerName: 'Bekzod Nurmatov',
      customerPhone: '+998 93 789 01 23',
      address: 'Shayxontohur 12-uy',
      amount: 312000,
      items: ['Lagman', 'Manti (6 dona)', 'Choy'],
      status: OrderStatusType.PREPARING,
      orderTime: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
    ),
    Order(
      id: 'ORD-008',
      customerName: 'Nilufar Abdullaeva',
      customerPhone: '+998 94 890 12 34',
      address: 'Mirobod 3-tor ko\'cha, 7-uy',
      amount: 45000,
      items: ['Hot Dog', 'Coffee Latte'],
      status: OrderStatusType.PENDING,
      orderTime: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    Order(
      id: 'ORD-009',
      customerName: 'Rustam Qodirov',
      customerPhone: '+998 91 901 23 45',
      address: 'Yunusobod 9-mavze, 34-uy',
      amount: 234000,
      items: ['Plov', 'Shashlik', 'Salat'],
      status: OrderStatusType.PREPARING,
      orderTime: DateTime.now().subtract(const Duration(hours: 2, minutes: 15)),
    ),
    Order(
      id: 'ORD-010',
      customerName: 'Zarina Usmonova',
      customerPhone: '+998 93 012 34 56',
      address: 'Chilonzor 5-kvartal, 89-uy',
      amount: 189000,
      items: ['Sushi Roll', 'Miso Soup'],
      status: OrderStatusType.READY_TO_PICKUP,
      orderTime: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
    ),
  ];


  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF7F8FC),
      child: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.only(top: 24,bottom: 24,left: 24,right: 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SizedBox(
                      height: constraints.maxHeight,
                      width: double.infinity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children:
                        OrderStatusType.values.map((status) {
                          final statusOrders = orders
                              .where((order) =>
                          order.status == status)
                              .toList();

                          return Expanded(
                            child: Padding(
                              padding:
                              const EdgeInsets.only(right: 12),
                              child: _buildStatusColumn(
                                status: status,
                                orders: statusOrders,
                                onOrderMoved: _moveOrder,
                                onOrderTap: _showOrderDetail,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ─── TOP BAR ────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100, width: 1.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buyurtmalar',
                style: GoogleFonts.arvo(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1D2E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Jami 10 ta buyurtma',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          // Search
          Container(
            width: 260,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'ID, mijoz yoki telefon...',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: Colors.grey.shade400),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(width: 14),

          // Ajratgich chiziq
          Container(width: 1, height: 30, color: AppColors.border),
          const SizedBox(width: 14),

          // Profil (notification + avatar)
          const ProfilIconWidget(),        ],
      ),
    );
  }

  // ─── CONTENT ─────────────────────────────────────────────────
  Widget _buildStatusColumn({
    required OrderStatusType status,
    required List<Order> orders,
    required Function(Order, OrderStatusType) onOrderMoved,
    required Function(Order) onOrderTap,
  }) {
    return Container( // ❗ Expanded olib tashlandi
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header o‘zgarmaydi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [status.color, status.color.withValues(alpha: 0.8)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(status.icon, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(
                      status.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${orders.length}',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          Expanded(
            child: orders.isEmpty
                ? const Center(child: Text("Bo‘sh"))
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return _buildOrderCard(
                  order: orders[index],
                  currentStatus: status,
                  onMove: onOrderMoved,
                  onTap: onOrderTap,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard({
    required Order order,
    required OrderStatusType currentStatus,
    required Function(Order, OrderStatusType) onMove,
    required Function(Order) onTap,
  }) {
    final statusColor = currentStatus.color;

    return Draggable<Order>(
      data: order,
      feedback: Material(
        elevation: 12,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                statusColor,
                statusColor.withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.drag_handle, color: Colors.white70, size: 32),
              const SizedBox(height: 16),
              Text(
                order.id,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color:            statusColor.withValues(alpha: 0.03),

            borderRadius: BorderRadius.circular(16),
            border: Border.all(color:             statusColor,width: 0.8
            ),
          ),
          child: Column(
            children: [
              Icon(
                _getStatusIcon(order.status),
                size: 32,
                color: statusColor.withOpacity(0.9),
              ),
              const SizedBox(height: 12),
              Text(
                order.id,
                style:  TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status.title,
                  style:
                  TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: GestureDetector(
        onTap: () => onTap(order),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color:            statusColor.withValues(alpha: 0.03),

                borderRadius: BorderRadius.circular(16),
                border: Border.all(color:             statusColor,width: 0.8
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _getStatusIcon(order.status),
                    size: 32,
                    color: statusColor.withOpacity(0.9),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    order.id,
                    style:  TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status.title,
                      style:
                      TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }



  IconData _getStatusIcon(OrderStatusType status) {
    switch (status) {
      case OrderStatusType.PENDING:
        return Icons.pending_actions;
      case OrderStatusType.PREPARING:
        return Icons.kitchen;
      case OrderStatusType.READY_TO_PICKUP:
        return Icons.inventory_2;
      case OrderStatusType.ACCEPTED:
        return Icons.check_circle;
      case OrderStatusType.ON_THE_WAY:
        return Icons.delivery_dining;
    }
  }

  void _moveOrder(Order order, OrderStatusType newStatus) {
    setState(() {
      final index = orders.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        orders[index].status = newStatus;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${order.id} holati "${newStatus.title}" ga o\'zgardi'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showOrderDetail(Order order) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => OrderDetailDialog(
        order: order,
        allStatuses: OrderStatusType.values.toList(),
        onMove: (newStatus) {
          _moveOrder(order, newStatus);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }
}



class OrderDetailDialog extends StatelessWidget {
  final Order order;
  final List<OrderStatusType> allStatuses;
  final void Function(OrderStatusType) onMove;

  const OrderDetailDialog({
    super.key,
    required this.order,
    required this.allStatuses,
    required this.onMove,
  });

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]} ',
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final status = order.status;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: status.color.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header (gradient)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          status.color,
                          status.color.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Column(
                        children: [
                    Row(
                    children: [
                    Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      status.icon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                    'Buyurtma #${order.id}',
                    style: const TextStyle(
                    color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded,
                  color: Colors.white),
            ),
            ],
          ),
          ],
        ),
      ),

      // Body
      Flexible(
        child: Container(
          color: Colors.white,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer info
                _SectionTitle(
                  icon: Icons.person_outline_rounded,
                  label: 'Mijoz ma\'lumotlari',
                  color: status.color,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.person_rounded,
                  label: 'Ism',
                  value: order.customerName,
                  color: status.color,
                ),
                _InfoRow(
                  icon: Icons.phone_rounded,
                  label: 'Telefon',
                  value: order.customerPhone,
                  color: status.color,
                ),
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  label: 'Manzil',
                  value: order.address,
                  color: status.color,
                ),
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Vaqt',
                  value: _formatDate(order.orderTime),
                  color: status.color,
                ),

                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 20),

                // Order items
                _SectionTitle(
                  icon: Icons.receipt_long_rounded,
                  label: 'Buyurtma tarkibi',
                  color: status.color,
                ),
                const SizedBox(height: 12),
                ...order.items.map((item) => _ItemRow(
                  item: item,
                  formatPrice: _formatPrice,
                  color: status.color,
                )),

                // Total
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: status.color.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: status.color.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Jami summa',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: status.color,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_formatPrice(order.amount)} so\'m',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: status.color,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 20),

                // Status change
                _SectionTitle(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Statusni o\'zgartirish',
                  color: status.color,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: allStatuses.map((s) {
                    final isCurrent = s == order.status;
                    return GestureDetector(
                      onTap: isCurrent ? null : () => onMove(s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: isCurrent
                              ? LinearGradient(
                            colors: [s.color, s.color.withOpacity(0.7)],
                          )
                              : null,
                          color: isCurrent
                              ? null
                              : s.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isCurrent
                                ? Colors.transparent
                                : s.color.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(s.icon,
                                size: 16,
                                color: isCurrent
                                    ? Colors.white
                                    : s.color),
                            const SizedBox(width: 6),
                            Text(
                              s.title,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isCurrent
                                    ? Colors.white
                                    : s.color,
                              ),
                            ),
                            if (isCurrent) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.check_rounded,
                                  size: 14, color: Colors.white),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      ],
    ),
    ),
    ),
    ),
    ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1A1A2E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String item;
  final String Function(int) formatPrice;
  final Color color;

  const _ItemRow({
    required this.item,
    required this.formatPrice,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Parse item name and price (simplified for demo)
    final parts = item.split(' - ');
    final name = parts[0];
    final price = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text(
              '1x',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
          ),
          if (price > 0)
            Text(
              '${formatPrice(price)} so\'m',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}

// Order model
class Order {
  final String id;
  final String customerName;
  final String customerPhone;
  final String address;
  final int amount;
  final List<String> items;
  OrderStatusType status;
  final DateTime orderTime;

  Order({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.amount,
    required this.items,
    required this.status,
    required this.orderTime,
  });
}

// Status enum
enum OrderStatusType {
  PENDING,
  PREPARING,
  READY_TO_PICKUP,
  ACCEPTED,
  ON_THE_WAY;

  String get title {
    switch (this) {
      case OrderStatusType.PENDING:
        return 'Yangi';
      case OrderStatusType.PREPARING:
        return 'Tayyorlanmoqda';
      case OrderStatusType.READY_TO_PICKUP:
        return 'Tayyor';
      case OrderStatusType.ACCEPTED:
        return 'Qabul qilindi';
      case OrderStatusType.ON_THE_WAY:
        return 'Yo\'lda';
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatusType.PENDING:
        return Icons.pending_actions;
      case OrderStatusType.PREPARING:
        return Icons.kitchen;
      case OrderStatusType.READY_TO_PICKUP:
        return Icons.inventory_2;
      case OrderStatusType.ACCEPTED:
        return Icons.check_circle;
      case OrderStatusType.ON_THE_WAY:
        return Icons.delivery_dining;
    }
  }

  Color get color {
    switch (this) {
      case OrderStatusType.PENDING:
        return const Color(0xFFF59E0B); // Yorqin to'q sariq
      case OrderStatusType.PREPARING:
        return const Color(0xFF10B981); // Yorqin yashil
      case OrderStatusType.READY_TO_PICKUP:
        return const Color(0xFF8B5CF6); // Yorqin binafsha
      case OrderStatusType.ACCEPTED:
        return const Color(0xFF3B82F6); // Yorqin ko'k
      case OrderStatusType.ON_THE_WAY:
        return const Color(0xFFEC4899); // Yorqin pushti
    }
  }
}