import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/core/services/storage_service.dart';

enum AppUserRole { vendor, supplier, driver }

class AppNotification {
  final String id;
  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final DateTime timestamp;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.icon,
    required this.iconColor,
    DateTime? timestamp,
    this.isRead = false,
  }) : timestamp = timestamp ?? DateTime.now();

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      icon: icon,
      iconColor: iconColor,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

// Watches the live database and turns real order/stock events into
// notifications for ONE specific user. This replaces the old
// NotificationService, which showed the same canned list to everyone
// regardless of what was actually happening in the app.
class _LiveNotificationEngine {
  final LocalDatabase database;
  final AppUserRole role;
  final String userId;
  final void Function(List<AppNotification>) onUpdate;

  final List<AppNotification> _items = [];
  Map<String, Order> _knownOrders = {};
  Set<String> _knownProductIds = {};
  bool _seededOrders = false;
  bool _seededProducts = false;

  StreamSubscription<List<Order>>? _orderSub;
  StreamSubscription<List<Product>>? _productSub;

  _LiveNotificationEngine({
    required this.database,
    required this.role,
    required this.userId,
    required this.onUpdate,
  }) {
    _orderSub = database.select(database.orders).watch().listen(_onOrders);
    _productSub = database
        .select(database.products)
        .watch()
        .listen(_onProducts);
  }

  void _push(AppNotification n) {
    // Avoid duplicate pushes if a rebuild fires twice with the same event.
    if (_items.any((existing) => existing.id == n.id)) return;
    _items.insert(0, n);
    if (_items.length > 40) {
      _items.removeRange(40, _items.length);
    }
    onUpdate(List.unmodifiable(_items));
  }

  void _onOrders(List<Order> orders) {
    // The first tick just seeds our "known" snapshot from whatever
    // already exists in the database. Without this, reopening the app
    // would dump every historical order into the bell at once.
    if (!_seededOrders) {
      _knownOrders = {for (final o in orders) o.id: o};
      _seededOrders = true;
      return;
    }

    for (final order in orders) {
      final previous = _knownOrders[order.id];

      if (previous == null) {
        // Brand-new order just appeared.
        if (role == AppUserRole.supplier && order.supplierId == userId) {
          _push(
            AppNotification(
              id: 'order_new_${order.id}',
              title: 'New Purchase Order',
              message:
                  '${order.goodsSummary} • ${order.totalPrice.toStringAsFixed(2)} GHS for ${order.deliveryDestination}',
              icon: Icons.shopping_cart,
              iconColor: const Color(0xFF22C55E),
            ),
          );
        }
        if (role == AppUserRole.driver &&
            order.status == 'pending' &&
            order.driverId == null) {
          _push(
            AppNotification(
              id: 'order_pending_${order.id}',
              title: 'New Delivery Pending',
              message:
                  'Pickup for ${order.deliveryDestination} is ready and unassigned',
              icon: Icons.pending_actions,
              iconColor: const Color(0xFFEAB308),
            ),
          );
        }
      } else if (previous.status != order.status) {
        if (order.status == 'delivered') {
          if (role == AppUserRole.vendor && order.chopBarId == userId) {
            _push(
              AppNotification(
                id: 'delivered_vendor_${order.id}',
                title: 'Delivery Completed',
                message:
                    'Your order to ${order.deliveryDestination} has arrived',
                icon: Icons.check_circle,
                iconColor: const Color(0xFF22C55E),
              ),
            );
          }
          if (role == AppUserRole.supplier && order.supplierId == userId) {
            _push(
              AppNotification(
                id: 'delivered_supplier_${order.id}',
                title: 'Delivery Successful',
                message: 'Your shipment reached ${order.deliveryDestination}',
                icon: Icons.check_circle,
                iconColor: const Color(0xFF22C55E),
              ),
            );
          }
          if (role == AppUserRole.driver && order.driverId == userId) {
            final fee = order.totalPrice >= 250 ? 35.0 : 20.0;
            _push(
              AppNotification(
                id: 'delivered_driver_${order.id}',
                title: 'Delivery Completed',
                message:
                    '${order.deliveryDestination} confirmed delivered • ${fee.toStringAsFixed(2)} GHS fee earned',
                icon: Icons.check_circle,
                iconColor: const Color(0xFF22C55E),
              ),
            );
          }
        } else if (role == AppUserRole.driver &&
            order.driverId == userId &&
            previous.driverId != userId) {
          _push(
            AppNotification(
              id: 'assigned_${order.id}',
              title: 'Delivery Assigned',
              message: 'Pickup for ${order.deliveryDestination} is now yours',
              icon: Icons.local_shipping,
              iconColor: const Color(0xFF3B82F6),
            ),
          );
        }
      }
    }

    _knownOrders = {for (final o in orders) o.id: o};
  }

  void _onProducts(List<Product> products) {
    if (!_seededProducts) {
      _knownProductIds = products.map((p) => p.id).toSet();
      _seededProducts = true;
      return;
    }

    if (role == AppUserRole.vendor) {
      for (final product in products) {
        if (!_knownProductIds.contains(product.id)) {
          _push(
            AppNotification(
              id: 'stock_${product.id}',
              title: 'New Stock Available',
              message:
                  '${product.name} just landed • ${product.unitPrice.toStringAsFixed(2)} GHS/unit',
              icon: Icons.inventory_2,
              iconColor: const Color(0xFF22C55E),
            ),
          );
        }
      }
    }

    if (role == AppUserRole.supplier) {
      for (final product in products) {
        if (product.supplierId == userId &&
            product.stockQuantity > 0 &&
            product.stockQuantity <= 10) {
          _push(
            AppNotification(
              id: 'lowstock_${product.id}_${product.stockQuantity}',
              title: 'Stock Low Alert',
              message:
                  '${product.name} down to ${product.stockQuantity} units — restock recommended',
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFFDC2626),
            ),
          );
        }
      }
    }

    _knownProductIds = products.map((p) => p.id).toSet();
  }

  void dispose() {
    _orderSub?.cancel();
    _productSub?.cancel();
  }
}

class NotificationBellWidget extends StatefulWidget {
  final AppUserRole role;
  final String userId;

  const NotificationBellWidget({
    super.key,
    required this.role,
    required this.userId,
  });

  @override
  State<NotificationBellWidget> createState() => _NotificationBellWidgetState();
}

class _NotificationBellWidgetState extends State<NotificationBellWidget> {
  late final _LiveNotificationEngine _engine;
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _engine = _LiveNotificationEngine(
      database: RepositoryProvider.of<LocalDatabase>(context),
      role: widget.role,
      userId: widget.userId,
      onUpdate: (items) {
        if (!mounted) return;
        setState(() {
          _notifications = items;
          _unreadCount = _notifications.where((n) => !n.isRead).length;
        });
      },
    );
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      _unreadCount = 0;
    });
  }

  void _showNotificationSheet(BuildContext context) {
    _markAllRead();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A365D),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_notifications.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(
                    widget.role == AppUserRole.vendor
                        ? Icons.store
                        : widget.role == AppUserRole.supplier
                        ? Icons.warehouse
                        : Icons.delivery_dining,
                    size: 14,
                    color: const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.role == AppUserRole.vendor
                        ? 'ChopBar Updates'
                        : widget.role == AppUserRole.supplier
                        ? 'Supply Chain Updates'
                        : 'Delivery Updates',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 64,
                            color: const Color(0xFFCBD5E1),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No notifications yet',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Real activity — orders, deliveries, stock —\nwill show up here as it happens.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final notification = _notifications[index];
                        return _buildNotificationCard(notification);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(AppNotification notification) {
    final diff = DateTime.now().difference(notification.timestamp);
    String timeAgo;
    if (diff.inMinutes < 1) {
      timeAgo = 'Just now';
    } else if (diff.inMinutes < 60) {
      timeAgo = '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      timeAgo = '${diff.inHours}h ago';
    } else {
      timeAgo = '${diff.inDays}d ago';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: notification.iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              notification.icon,
              color: notification.iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF1A365D),
                        ),
                      ),
                    ),
                    Text(
                      timeAgo,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => _showNotificationSheet(context),
          tooltip: 'Notifications',
        ),
        if (_unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFDC2626),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                _unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
