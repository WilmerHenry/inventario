import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? sku;
  final int stockQuantity;
  final String? imageUrl;
  final String? categoryId;

  const Product({
    required this.id,
    required this.name,
    this.description,
    this.sku,
    required this.stockQuantity,
    this.imageUrl,
    this.categoryId,
  });

  @override
  List<Object?> get props => [id, name, description, sku, stockQuantity, imageUrl, categoryId];
}