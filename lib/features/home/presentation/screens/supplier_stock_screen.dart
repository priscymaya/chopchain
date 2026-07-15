import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_event.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_state.dart';
import 'package:chopchain/features/home/presentation/widgets/notification_bell.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class SupplierStockScreen extends StatefulWidget {
  final String supplierId;

  const SupplierStockScreen({super.key, required this.supplierId});

  @override
  State<SupplierStockScreen> createState() => _SupplierStockScreenState();
}

class _SupplierStockScreenState extends State<SupplierStockScreen> {
  // Helper to color-code the dynamic category badges
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return const Color(0xFFC6F6D5); // Light Green
      case 'meats':
        return const Color(0xFFFED7D7); // Light Red
      case 'tubers':
        return const Color(0xFFFEF3C7); // Muted Light Yellow/Brown
      case 'grains':
        return const Color(0xFFEBF8FF); // Soft Blue
      case 'spices':
        return const Color(0xFFE2E8F0); // Cool Grey
      default:
        return const Color(0xFFEDF2F7);
    }
  }

  Color _getCategoryTextColor(String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return const Color(0xFF22543D);
      case 'meats':
        return const Color(0xFF742A2A);
      case 'tubers':
        return const Color(0xFF92400E);
      case 'grains':
        return const Color(0xFF2B6CB0);
      case 'spices':
        return const Color(0xFF4A5568);
      default:
        return const Color(0xFF2D3748);
    }
  }

  void _showAddProductBottomSheet(BuildContext context) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController();
    String selectedCategory = 'Tubers';
    bool hasPhoto = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Add Bulk Stock Batch',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: () {
                        setModalState(() {
                          hasPhoto = true;
                        });
                      },
                      child: Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[800]
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: hasPhoto
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2E8F0),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: Color(0xFF2F855A),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Batch Photo Captured',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.cancel,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () =>
                                          setModalState(() => hasPhoto = false),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 36,
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Capture Batch Picture',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Item Category',
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items:
                          ['Tubers', 'Grains', 'Meats', 'Vegetables', 'Spices']
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                      onChanged: (val) {
                        if (val != null) selectedCategory = val;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Product Title (e.g., White Yam Bulk)',
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Unit Price (GHS)',
                              contentPadding: const EdgeInsets.all(16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: quantityController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Initial Qty',
                              contentPadding: const EdgeInsets.all(16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameController.text.isNotEmpty &&
                              priceController.text.isNotEmpty &&
                              quantityController.text.isNotEmpty) {
                            BlocProvider.of<CatalogBloc>(context).add(
                              AddProductRequested(
                                name: nameController.text.trim(),
                                category: selectedCategory,
                                unitPrice: double.parse(priceController.text),
                                stockQuantity: int.parse(
                                  quantityController.text,
                                ),
                                supplierId: widget.supplierId,
                              ),
                            );
                            Navigator.pop(bottomSheetContext);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A365D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Save Batch Entry',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: 'Warehouse Hub',
        actions: [
          IconButton(
            tooltip: 'Refresh stock',
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                BlocProvider.of<CatalogBloc>(context).add(LoadCatalog()),
          ),
          NotificationBellWidget(
            role: AppUserRole.supplier,
            userId: widget.supplierId,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProductBottomSheet(context),
        backgroundColor: const Color(0xFF1A365D),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Batch',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          if (state is CatalogLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CatalogLoaded) {
            // Null-safe check to handle empty product lists safely
            final products = state.products;
            final myStock = products
                .where((p) => p.supplierId == widget.supplierId)
                .toList();

            if (myStock.isEmpty) {
              return Center(
                child: Text(
                  'No stock batches listed.\nTap "Add Batch" to populate items.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myStock.length,
              itemBuilder: (context, index) {
                final product = myStock[index];
                final isLow = product.stockQuantity <= 10;
                final categoryStr = product.category;

                return Card(
                  color: Theme.of(context).cardColor,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getCategoryColor(categoryStr),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  categoryStr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _getCategoryTextColor(categoryStr),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${product.unitPrice.toStringAsFixed(2)} GHS',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isLow
                                    ? const Color(0xFFFFFBEB)
                                    : const Color(0xFFC6F6D5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Qty: ${product.stockQuantity}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isLow
                                      ? const Color(0xFFB45309)
                                      : const Color(0xFF22543D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            // Fallback UI if state is Initial or Error state
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Supplier Stock Hub is currently loading...',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      BlocProvider.of<CatalogBloc>(context).add(LoadCatalog());
                    },
                    child: const Text('Reload Stock'),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
