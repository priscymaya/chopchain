import 'package:equatable/equatable.dart';

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

class LoadCatalog extends CatalogEvent {}

class AddProductRequested extends CatalogEvent {
  final String name;
  final String category;
  final double unitPrice;
  final int stockQuantity;
  final String supplierId;

  const AddProductRequested({
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.stockQuantity,
    required this.supplierId,
  });

  @override
  List<Object?> get props => [
    name,
    category,
    unitPrice,
    stockQuantity,
    supplierId,
  ];
}
