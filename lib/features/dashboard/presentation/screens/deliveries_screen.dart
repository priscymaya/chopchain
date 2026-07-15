import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drift/drift.dart' show Value;
import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_event.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_state.dart';
import 'package:chopchain/features/home/presentation/widgets/notification_bell.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class DeliveriesScreen extends StatefulWidget {
  final String userRole;
  final String userId;

  const DeliveriesScreen({
    super.key,
    required this.userRole,
    required this.userId,
  });

  @override
  State<DeliveriesScreen> createState() => _DeliveriesScreenState();
}

class _DeliveriesScreenState extends State<DeliveriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _initializeTabController();
  }

  void _initializeTabController() {
    int tabCount = widget.userRole == 'driver' ? 3 : 2;
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _markAsShipped(BuildContext context, Order order) async {
    final database = RepositoryProvider.of<LocalDatabase>(context);
    await (database.update(database.orders)
          ..where((o) => o.id.equals(order.id)))
        .write(const OrdersCompanion(status: Value('accepted')));

    if (context.mounted) {
      BlocProvider.of<DriverBloc>(context).add(LoadAvailableDeliveries());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order #${order.id.substring(0, 5)} marked as shipped!'),
          backgroundColor: const Color(0xFF22C55E),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _getTabsForRole();

    return Scaffold(
      appBar: AppHeader(
        title: widget.userRole == 'driver'
            ? 'Delivery Tasks'
            : widget.userRole == 'supplier'
                ? 'Outbound Deliveries'
                : 'My Deliveries',
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: tabs,
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh deliveries',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              BlocProvider.of<DriverBloc>(context).add(LoadAvailableDeliveries());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Deliveries refreshed'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          _buildNotificationBellForRole(),
        ],
      ),
      body: BlocBuilder<DriverBloc, DriverState>(
        builder: (context, state) {
          if (state is DriverLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DriverLoaded) {
            return TabBarView(
              controller: _tabController,
              children: _buildTabContent(state.activeDeliveries),
            );
          }
          return const Center(child: Text('Failed to load deliveries.'));
        },
      ),
    );
  }

  List<Tab> _getTabsForRole() {
    if (widget.userRole == 'driver') {
      return const [
        Tab(text: 'Pending'),
        Tab(text: 'Ongoing'),
        Tab(text: 'Completed'),
      ];
    } else if (widget.userRole == 'supplier') {
      return const [Tab(text: 'Ready to Send'), Tab(text: 'Shipped')];
    } else {
      return const [Tab(text: 'Pending'), Tab(text: 'Completed')];
    }
  }

  List<Widget> _buildTabContent(List<Order> allOrders) {
    if (widget.userRole == 'driver') {
      final pending = allOrders.where((o) => (o.status == 'pending' || o.status == 'accepted') && o.driverId == null).toList();
      final ongoing = allOrders.where((o) => o.status == 'in_transit' && o.driverId == widget.userId).toList();
      final completed = allOrders.where((o) => o.status == 'delivered' && o.driverId == widget.userId).toList();

      return [
        _buildDeliveryList(pending, 'pending', 'driver'),
        _buildDeliveryList(ongoing, 'ongoing', 'driver'),
        _buildDeliveryList(completed, 'completed', 'driver'),
      ];
    } else if (widget.userRole == 'supplier') {
      final ready = allOrders.where((o) => o.supplierId == widget.userId && o.status == 'pending').toList();
      final shipped = allOrders.where((o) => o.supplierId == widget.userId && o.status != 'pending').toList();

      return [
        _buildDeliveryList(ready, 'pending', 'supplier'),
        _buildDeliveryList(shipped, 'completed', 'supplier'),
      ];
    } else {
      final pending = allOrders.where((o) => o.chopBarId == widget.userId && o.status != 'delivered').toList();
      final completed = allOrders.where((o) => o.chopBarId == widget.userId && o.status == 'delivered').toList();

      return [
        _buildDeliveryList(pending, 'pending', 'vendor'),
        _buildDeliveryList(completed, 'completed', 'vendor'),
      ];
    }
  }

  Widget _buildDeliveryList(List<Order> deliveries, String tabStatus, String role) {
    if (deliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              tabStatus == 'pending'
                  ? Icons.schedule
                  : tabStatus == 'ongoing'
                  ? Icons.local_shipping
                  : Icons.check_circle,
              size: 64,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 16),
            Text(
              role == 'supplier'
                  ? tabStatus == 'pending'
                      ? 'No items ready to send'
                      : 'No shipped items'
                  : 'No $tabStatus deliveries',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: deliveries.length,
      itemBuilder: (context, index) {
        final order = deliveries[index];
        return _buildDeliveryCard(order, role);
      },
    );
  }

  Widget _buildDeliveryCard(Order order, String role) {
    Color statusColor;
    IconData statusIcon;

    if (order.status == 'pending' || order.status == 'accepted') {
      statusColor = const Color(0xFFEAB308);
      statusIcon = Icons.schedule;
    } else if (order.status == 'in_transit') {
      statusColor = const Color(0xFF3B82F6);
      statusIcon = Icons.local_shipping;
    } else {
      statusColor = const Color(0xFF22C55E);
      statusIcon = Icons.check_circle;
    }

    final formattedEta = order.status == 'delivered'
        ? 'Delivery completed'
        : order.status == 'in_transit'
            ? 'Expected in 25–40 minutes'
            : 'Awaiting driver assignment';

    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invoice: #${order.id.substring(0, 6)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.goodsSummary,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        order.status.replaceAll('_', ' ').toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'To: ${order.deliveryDestination}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Amount: ${order.totalPrice.toStringAsFixed(2)} GHS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      Text(
                        'ETA: $formattedEta',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (role == 'driver') ...[
              if (order.status == 'pending' || order.status == 'accepted') ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A365D),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      BlocProvider.of<DriverBloc>(context).add(
                        AcceptDeliveryRequested(
                          orderId: order.id,
                          driverId: widget.userId,
                        ),
                      );
                    },
                    child: const Text('Accept Delivery'),
                  ),
                ),
              ] else if (order.status == 'in_transit') ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      BlocProvider.of<DriverBloc>(context).add(
                        CompleteDeliveryRequested(orderId: order.id),
                      );
                    },
                    child: const Text('Mark as Delivered'),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC6F6D5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Color(0xFF22C55E),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Delivered successfully',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF22543D),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else if (role == 'supplier') ...[
              if (order.status == 'pending') ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A365D),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => _markAsShipped(context, order),
                    child: const Text('Mark as Shipped'),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC6F6D5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_shipping,
                        color: Color(0xFF22C55E),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.status == 'delivered' ? 'Delivered successfully' : 'Shipped & awaiting driver pickup',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF22543D),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: order.status == 'delivered'
                      ? const Color(0xFFC6F6D5)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      order.status == 'delivered'
                          ? Icons.check_circle
                          : Icons.schedule,
                      color: order.status == 'delivered'
                          ? const Color(0xFF22543D)
                          : const Color(0xFFB45309),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.status == 'delivered'
                            ? 'Delivered successfully'
                            : order.status == 'in_transit'
                                ? 'Dispatched (in transit)'
                                : order.status == 'accepted'
                                    ? 'Awaiting driver assignment'
                                    : 'Awaiting supplier dispatch',
                        style: TextStyle(
                          fontSize: 12,
                          color: order.status == 'delivered'
                              ? const Color(0xFF22543D)
                              : const Color(0xFFB45309),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  AppUserRole _mapRole() {
    switch (widget.userRole) {
      case 'driver':
        return AppUserRole.driver;
      case 'supplier':
        return AppUserRole.supplier;
      default:
        return AppUserRole.vendor;
    }
  }

  Widget _buildNotificationBellForRole() {
    return NotificationBellWidget(role: _mapRole(), userId: widget.userId);
  }
}
