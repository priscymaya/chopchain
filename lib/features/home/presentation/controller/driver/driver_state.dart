import 'package:equatable/equatable.dart';
import 'package:chopchain/core/services/storage_service.dart';

abstract class DriverState extends Equatable {
  const DriverState();

  @override
  List<Object?> get props => [];
}

class DriverLoading extends DriverState {}

class DriverLoaded extends DriverState {
  final List<Order> activeDeliveries;

  const DriverLoaded(this.activeDeliveries);

  @override
  List<Object?> get props => [activeDeliveries];
}
