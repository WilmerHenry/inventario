import 'package:equatable/equatable.dart';

class InventoryLog extends Equatable {
  final String id;
  final String productId;
  final String productName; // Para mostrar en la UI
  final String type; // 'IN' o 'OUT'
  final int quantity;
  final String? reason;
  final DateTime createdAt;

  const InventoryLog({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    this.reason,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    type,
    quantity,
    reason,
    createdAt,
  ];
}
