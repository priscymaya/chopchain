import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_event.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_state.dart';
import 'package:chopchain/core/services/storage_service.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final LocalDatabase database;

  CatalogBloc({required this.database}) : super(CatalogLoading()) {
    on<LoadCatalog>(_onLoadCatalog);
    on<AddProductRequested>(_onAddProductRequested);
  }

  Future<void> _onLoadCatalog(
    LoadCatalog event,
    Emitter<CatalogState> emit,
  ) async {
    emit(CatalogLoading());
    try {
      final products = await database.select(database.products).get();
      emit(CatalogLoaded(products));
    } catch (e) {
      emit(const CatalogError('Failed to fetch inventory catalog.'));
    }
  }

  Future<void> _onAddProductRequested(
    AddProductRequested event,
    Emitter<CatalogState> emit,
  ) async {
    try {
      final companion = ProductsCompanion.insert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        supplierId: event.supplierId,
        name: event.name,
        category: event.category,
        unitPrice: event.unitPrice,
        stockQuantity: event.stockQuantity,
      );

      await database.into(database.products).insert(companion);
      // Automatically reload catalog state after injection
      add(LoadCatalog());
    } catch (e) {
      emit(const CatalogError('Failed to save item to inventory.'));
    }
  }
}
