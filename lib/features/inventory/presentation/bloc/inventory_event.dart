import 'package:equatable/equatable.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

// Orden para refrescar o cargar la lista de productos
class LoadInventory extends InventoryEvent {}

// Evento para filtrar productos por búsqueda
class SearchInventory extends InventoryEvent {
  final String query;

  const SearchInventory(this.query);

  @override
  List<Object?> get props => [query];
}

class AddProductMovement extends InventoryEvent {
  final String productId;
  final String type; // 'IN' o 'OUT'
  final int quantity;
  final String? reason;

  const AddProductMovement({
    required this.productId,
    required this.type,
    required this.quantity,
    this.reason,
  });

  @override
  List<Object?> get props => [productId, type, quantity, reason];
}

class LoadInventoryLogs extends InventoryEvent {
  final int limit;

  const LoadInventoryLogs({this.limit = 50});

  @override
  List<Object?> get props => [limit];
}

// Evento para crear un nuevo producto
class CreateProduct extends InventoryEvent {
  final String name;
  final String? sku;
  final String? description;
  final int initialStock;

  const CreateProduct({
    required this.name,
    this.sku,
    this.description,
    this.initialStock = 0,
  });

  @override
  List<Object?> get props => [name, sku, description, initialStock];
}
