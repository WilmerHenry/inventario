import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/inventory_log.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

// Estado inicial: El sistema está apagado o en standby
class InventoryInitial extends InventoryState {}

// Estado de carga: El HUD está escaneando la base de datos
class InventoryLoading extends InventoryState {}

// Estado de éxito: Tenemos los datos listos para mostrar
class InventoryLoaded extends InventoryState {
  final List<Product> products;
  final List<Product> filteredProducts; // Para búsqueda
  final String searchQuery;

  const InventoryLoaded(
    this.products, {
    List<Product>? filteredProducts,
    this.searchQuery = '',
  }) : filteredProducts = filteredProducts ?? products;

  // Lista que se muestra en la UI (filtrada o completa)
  List<Product> get displayProducts =>
      searchQuery.isEmpty ? products : filteredProducts;

  @override
  List<Object?> get props => [products, filteredProducts, searchQuery];

  // Método para crear una copia con búsqueda
  InventoryLoaded copyWithSearch(String query) {
    if (query.isEmpty) {
      return InventoryLoaded(products, searchQuery: '');
    }

    final filtered = products.where((product) {
      final nameLower = product.name.toLowerCase();
      final skuLower = (product.sku ?? '').toLowerCase();
      final queryLower = query.toLowerCase();
      return nameLower.contains(queryLower) || skuLower.contains(queryLower);
    }).toList();

    return InventoryLoaded(
      products,
      filteredProducts: filtered,
      searchQuery: query,
    );
  }
}

// Estado de error: Algo falló en la conexión
class InventoryError extends InventoryState {
  final String message;
  const InventoryError(this.message);

  @override
  List<Object?> get props => [message];
}

// Estado de operación exitosa (para mostrar feedback)
class InventoryOperationSuccess extends InventoryState {
  final String message;
  const InventoryOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// Estados para logs
class InventoryLogsLoading extends InventoryState {}

class InventoryLogsLoaded extends InventoryState {
  final List<InventoryLog> logs;
  const InventoryLogsLoaded(this.logs);

  @override
  List<Object?> get props => [logs];
}

class InventoryLogsError extends InventoryState {
  final String message;
  const InventoryLogsError(this.message);

  @override
  List<Object?> get props => [message];
}
