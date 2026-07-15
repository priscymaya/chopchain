import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drift/drift.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_event.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_state.dart';
import 'package:chopchain/core/services/storage_service.dart';

class DriverBloc extends Bloc<DriverEvent, DriverState> {
  final LocalDatabase database;

  DriverBloc({required this.database}) : super(DriverLoading()) {
    on<LoadAvailableDeliveries>(_onLoadAvailableDeliveries);
    on<AcceptDeliveryRequested>(_onAcceptDeliveryRequested);
    on<CompleteDeliveryRequested>(_onCompleteDeliveryRequested);
  }

  Future<void> _onLoadAvailableDeliveries(
    LoadAvailableDeliveries event,
    Emitter<DriverState> emit,
  ) async {
    emit(DriverLoading());
    // Fetch orders that are either completely pending or currently assigned to a run
    final orders = await database.select(database.orders).get();
    emit(DriverLoaded(orders));
  }

  Future<void> _onAcceptDeliveryRequested(
    AcceptDeliveryRequested event,
    Emitter<DriverState> emit,
  ) async {
    await (database.update(
      database.orders,
    )..where((o) => o.id.equals(event.orderId))).write(
      OrdersCompanion(
        driverId: Value(event.driverId),
        status: const Value('in_transit'),
      ),
    );
    add(LoadAvailableDeliveries());
  }

  Future<void> _onCompleteDeliveryRequested(
    CompleteDeliveryRequested event,
    Emitter<DriverState> emit,
  ) async {
    await (database.update(database.orders)
          ..where((o) => o.id.equals(event.orderId)))
        .write(const OrdersCompanion(status: Value('delivered')));
    add(LoadAvailableDeliveries());
  }
}
