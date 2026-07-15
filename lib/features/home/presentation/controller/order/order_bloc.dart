import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drift/drift.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_event.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_state.dart';
import 'package:chopchain/core/services/storage_service.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final LocalDatabase database;

  OrderBloc({required this.database}) : super(OrderInitial()) {
    on<PlaceOrderRequested>(_onPlaceOrderRequested);
  }

  Future<void> _onPlaceOrderRequested(
    PlaceOrderRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderProcessing());
    try {
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();
      final stockUpdates = <String, int>{};
      final goods = <String>[];
      String? supplierId;

      for (final entry in event.cartItems.entries) {
        final matchedProducts = await (database.select(
          database.products,
        )..where((product) => product.id.equals(entry.key))).get();

        if (matchedProducts.isNotEmpty) {
          final product = matchedProducts.first;
          stockUpdates[product.id] = product.stockQuantity - entry.value;
          goods.add('${product.name} × ${entry.value}');
          supplierId ??= product.supplierId;
        }
      }

      // 1. Inject parent entry into local SQLite Orders table
      final orderCompanion = OrdersCompanion.insert(
        id: orderId,
        chopBarId: event.chopBarId,
        supplierId: Value(supplierId),
        status: 'pending',
        totalPrice: event.totalAmount,
        deliveryDestination: Value(event.deliveryDestination),
        goodsSummary: Value(
          goods.isEmpty ? 'Mixed wholesale goods' : goods.join(', '),
        ),
      );
      await database.into(database.orders).insert(orderCompanion);

      // 2. Loop through individual items and decrement live product warehouse levels
      for (final update in stockUpdates.entries) {
        await (database.update(
          database.products,
        )..where((product) => product.id.equals(update.key))).write(
          ProductsCompanion(stockQuantity: Value(update.value)),
        );
      }

      emit(OrderSuccess());
    } catch (e) {
      emit(
        const OrderFailure(
          'Transactional processing failed. Stockout or lock issue.',
        ),
      );
    }
  }
}
