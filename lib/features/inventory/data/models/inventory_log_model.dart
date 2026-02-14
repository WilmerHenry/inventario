import '../../domain/entities/inventory_log.dart';

class InventoryLogModel extends InventoryLog {
  const InventoryLogModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.type,
    required super.quantity,
    super.reason,
    required super.createdAt,
  });

  /// Transforma el JSON de Supabase a un objeto de Dart
  factory InventoryLogModel.fromJson(Map<String, dynamic> json) {
    return InventoryLogModel(
      id: json['id'],
      productId: json['product_id'],
      // Supabase puede hacer un JOIN, así que obtenemos el nombre del producto
      productName:
          json['product_name'] ?? json['products']?['name'] ?? 'Unknown',
      type: json['type'],
      quantity: json['quantity'] ?? 0,
      reason: json['reason'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  /// Transforma el objeto de Dart a un mapa para enviar a Supabase
  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'reason': reason,
    };
  }
}
