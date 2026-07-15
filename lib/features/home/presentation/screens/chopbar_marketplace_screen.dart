import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_event.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_state.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_event.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_state.dart';
import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/features/home/presentation/widgets/notification_bell.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class ChopBarMarketplaceScreen extends StatefulWidget {
  final String vendorId;

  const ChopBarMarketplaceScreen({super.key, required this.vendorId});

  @override
  State<ChopBarMarketplaceScreen> createState() =>
      _ChopBarMarketplaceScreenState();
}

class _ChopBarMarketplaceScreenState extends State<ChopBarMarketplaceScreen> {
  String _activeCategory = 'All';
  final Map<String, int> _cart = {};

  final List<String> _categories = [
    'All',
    'Tubers',
    'Grains',
    'Meats',
    'Vegetables',
    'Spices',
  ];

  void _refreshMarketplace() {
    BlocProvider.of<CatalogBloc>(context).add(LoadCatalog());
  }

  void _addToCart(String productId) {
    setState(() {
      _cart[productId] = (_cart[productId] ?? 0) + 1;
    });
  }

  void _removeFromCart(String productId) {
    setState(() {
      if (_cart.containsKey(productId)) {
        if (_cart[productId] == 1) {
          _cart.remove(productId);
        } else {
          _cart[productId] = _cart[productId]! - 1;
        }
      }
    });
  }

  void _showCheckoutSheet(
    BuildContext context,
    List<Product> availableProducts,
  ) {
    double totalBill = 0;
    final List<Map<String, dynamic>> finalItems = [];
    final destinationController = TextEditingController();

    _cart.forEach((productId, qty) {
      final product = availableProducts.firstWhere((p) => p.id == productId);
      final double subtotal = product.unitPrice * qty;
      totalBill += subtotal;
      finalItems.add({'product': product, 'qty': qty, 'subtotal': subtotal});
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is OrderSuccess) {
              setState(() {
                _cart.clear();
              });
              BlocProvider.of<CatalogBloc>(context).add(LoadCatalog());
              Navigator.pop(context);
              final deliveryFee = totalBill >= 250 ? 35.0 : 20.0;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Order queued for drivers. Delivery estimate: ${deliveryFee.toStringAsFixed(2)} GHS.',
                  ),
                  backgroundColor: const Color(0xFF2F855A),
                ),
              );
            } else if (state is OrderFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Review Batch Invoice',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/9/93/New-mtn-logo.png', // Temporary network placeholder for verification
                      height: 30,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.payment, color: Color(0xFFFFCC00)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...finalItems.map((item) {
                  final Product p = item['product'];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${p.name} (x${item['qty']})',
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          '${item['subtotal'].toStringAsFixed(2)} GHS',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 32, color: Color(0xFFE2E8F0)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount Due:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${totalBill.toStringAsFixed(2)} GHS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: destinationController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Delivery destination',
                    hintText: 'e.g. Adabraka Chop Bar, Accra',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // MoMo Branded Checkout Call-to-Action
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      final destination = destinationController.text.trim();
                      if (destination.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please add a delivery destination.'),
                            backgroundColor: Color(0xFFDD6B20),
                          ),
                        );
                        return;
                      }
                      BlocProvider.of<OrderBloc>(context).add(
                        PlaceOrderRequested(
                          chopBarId: widget.vendorId,
                          totalAmount: totalBill,
                          deliveryDestination: destination,
                          cartItems: Map.from(_cart),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCC00), // MoMo Yellow
                      foregroundColor: const Color(0xFF1A365D), // Contrast text
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone_android, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Pay with MTN MoMo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalogState) {
        final List<Product> rawProducts = catalogState is CatalogLoaded
            ? catalogState.products
            : [];

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppHeader(
            title: 'Marketplace Procurement',
            actions: [
              IconButton(
                tooltip: 'Refresh marketplace and delivery status',
                icon: const Icon(Icons.refresh),
                onPressed: _refreshMarketplace,
              ),
              NotificationBellWidget(
                role: AppUserRole.vendor,
                userId: widget.vendorId,
              ),
            ],
          ),
          body: Column(
            children: [
              // Delivery tracker removed - notifications moved to bell icon
              Container(
                height: 60,
                color: Colors.white,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _activeCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        selectedColor: const Color(
                          0xFFFFFBEB,
                        ), // Soft yellow tint for inactive selection
                        selectedShadowColor: Colors.transparent,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? const Color(0xFFB45309)
                              : const Color(0xFF64748B),
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => _activeCategory = cat);
                        },
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: catalogState is CatalogLoading
                    ? const Center(child: CircularProgressIndicator())
                    : rawProducts.isEmpty
                    ? const Center(
                        child: Text(
                          'No warehouse stock posted yet.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _activeCategory == 'All'
                            ? rawProducts.length
                            : rawProducts
                                  .where(
                                    (p) =>
                                        p.category.toLowerCase() ==
                                        _activeCategory.toLowerCase(),
                                  )
                                  .length,
                        itemBuilder: (context, index) {
                          final displayedItems = _activeCategory == 'All'
                              ? rawProducts
                              : rawProducts
                                    .where(
                                      (p) =>
                                          p.category.toLowerCase() ==
                                          _activeCategory.toLowerCase(),
                                    )
                                    .toList();

                          final product = displayedItems[index];
                          final cartQty = _cart[product.id] ?? 0;

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${product.unitPrice.toStringAsFixed(2)} GHS / unit',
                                          style: const TextStyle(
                                            color: Color(0xFF3182CE),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (cartQty == 0)
                                    ElevatedButton.icon(
                                      onPressed: () => _addToCart(product.id),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF1A365D,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.add_shopping_cart,
                                        size: 18,
                                      ),
                                      label: const Text('Add'),
                                    )
                                  else
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFFCBD5E1),
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(
                                              Icons.remove,
                                              size: 18,
                                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                            ),
                                            onPressed: () =>
                                                _removeFromCart(product.id),
                                          ),
                                          Text(
                                            '$cartQty',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              Icons.add,
                                              size: 18,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                            onPressed: () =>
                                                _addToCart(product.id),
                                          ),
                                        ],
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
          bottomNavigationBar: _cart.isNotEmpty
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () =>
                            _showCheckoutSheet(context, rawProducts),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFFFFCC00,
                          ), // MoMo Yellow Action
                          foregroundColor: const Color(0xFF1A365D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shopping_bag),
                            const SizedBox(width: 12),
                            Text(
                              'Review Batch Order (${_cart.values.fold(0, (sum, item) => sum + item)} items)',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
