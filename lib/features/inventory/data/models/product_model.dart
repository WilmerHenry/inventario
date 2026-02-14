import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    super.description,
    super.sku,
    required super.stockQuantity,
    super.imageUrl,
    super.categoryId,
  });

  /// Transforma el JSON de Supabase a un objeto de Dart
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      sku: json['sku'],
      // Aquí ocurre la traducción: del SQL 'stock_quantity' al Dart 'stockQuantity'
      stockQuantity: json['stock_quantity'] ?? 0,
      imageUrl: json['image_url'],
      categoryId: json['category_id'],
    );
  }

  /// Transforma el objeto de Dart a un mapa para enviar a Supabase
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'sku': sku,
      'stock_quantity': stockQuantity,
      'image_url': imageUrl,
      'category_id': categoryId,
    };
  }
}