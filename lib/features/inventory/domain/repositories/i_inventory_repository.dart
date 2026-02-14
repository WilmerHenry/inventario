import '../entities/product.dart';
import '../entities/inventory_log.dart';

abstract class IInventoryRepository {
  /// Obtiene la lista completa de productos desde el backend
  Future<List<Product>> getProducts();

  /// Crea un nuevo producto en el inventario
  Future<Product> addProduct({
    required String name,
    String? description,
    String? sku,
    int initialStock = 0,
    String? imageUrl,
    String? categoryId,
  });

  /// Registra un movimiento (Entrada/Salida) en el historial
  /// Esto disparará el Trigger en Supabase automáticamente
  Future<void> addMovement({
    required String productId,
    required String type, // 'IN' o 'OUT'
    required int quantity,
    String? reason,
  });

  /// Obtiene el historial de logs de inventario
  /// Ordenados por fecha descendente (más recientes primero)
  Future<List<InventoryLog>> getLogs({int limit = 50});
}
