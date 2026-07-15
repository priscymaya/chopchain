import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class PlaceOrderRequested extends OrderEvent {
  final String chopBarId;
  final double totalAmount;
  final String deliveryDestination;
  final Map<String, int> cartItems; // Maps item productId -> chosen quantity

  const PlaceOrderRequested({
    required this.chopBarId,
    required this.totalAmount,
    required this.deliveryDestination,
    required this.cartItems,
  });

  @override
  List<Object?> get props => [
    chopBarId,
    totalAmount,
    deliveryDestination,
    cartItems,
  ];
}
