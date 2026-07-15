import 'package:equatable/equatable.dart';

abstract class DriverEvent extends Equatable {
  const DriverEvent();

  @override
  List<Object?> get props => [];
}

class LoadAvailableDeliveries extends DriverEvent {}

class AcceptDeliveryRequested extends DriverEvent {
  final String orderId;
  final String driverId;

  const AcceptDeliveryRequested({
    required this.orderId,
    required this.driverId,
  });

  @override
  List<Object?> get props => [orderId, driverId];
}

class CompleteDeliveryRequested extends DriverEvent {
  final String orderId;

  const CompleteDeliveryRequested({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
