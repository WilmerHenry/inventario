import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/inventory_log.dart';
import '../../domain/repositories/i_inventory_repository.dart';
import '../models/product_model.dart';
import '../models/inventory_log_model.dart';

class SupabaseInventoryRepository implements IInventoryRepository {
  final SupabaseClient _supabase;

  SupabaseInventoryRepository(this._supabase);

  @override
  Future<List<Product>> getProducts() async {
    try {
      // Consultamos la tabla 'products' en Supabase
      final response = await _supabase
          .from('products')
          .select()
          .order('name', ascending: true);

      // Convertimos la lista de JSON a una lista de ProductModel
      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener productos: $e');
    }
  }

  @override
  Future<Product> addProduct({
    required String name,
    String? description,
    String? sku,
    int initialStock = 0,
    String? imageUrl,
    String? categoryId,
  }) async {
    try {
      // Insertamos el nuevo producto en Supabase
      final response = await _supabase
          .from('products')
          .insert({
            'name': name,
            'description': description,
            'sku': sku,
            'stock_quantity': initialStock,
            'image_url': imageUrl,
            'category_id': categoryId,
          })
          .select()
          .single();

      // Convertimos la respuesta a ProductModel
      return ProductModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('El SKU "$sku" ya está registrado en el sistema.');
      }
      throw Exception('Error de base de datos: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado al crear producto: $e');
    }
  }

  @override
  Future<void> addMovement({
    required String productId,
    required String type,
    required int quantity,
    String? reason,
  }) async {
    try {
      // Insertamos en la tabla 'inventory_logs'
      // Esto activará automáticamente el Trigger que creaste en SQL
      await _supabase.from('inventory_logs').insert({
        'product_id': productId,
        'type': type,
        'quantity': quantity,
        'reason': reason,
      });
    } catch (e) {
      throw Exception('Error al registrar movimiento: $e');
    }
  }

  @override
  Future<List<InventoryLog>> getLogs({int limit = 50}) async {
    try {
      // Consultamos los logs con un JOIN a la tabla products para obtener el nombre
      final response = await _supabase
          .from('inventory_logs')
          .select('*, products!inner(name)')
          .order('created_at', ascending: false)
          .limit(limit);

      // Convertimos la lista de JSON a una lista de InventoryLogModel
      return (response as List).map((json) {
        // Extraemos el nombre del producto del JOIN
        final productName = json['products']?['name'] ?? 'Unknown';
        // Creamos un JSON modificado con el nombre del producto
        final modifiedJson = Map<String, dynamic>.from(json);
        modifiedJson['product_name'] = productName;
        return InventoryLogModel.fromJson(modifiedJson);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener logs: $e');
    }
  }
}
