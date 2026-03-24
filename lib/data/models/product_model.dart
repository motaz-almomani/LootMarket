import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.type,
    required super.categoryId,
    required super.sellerId,
    required super.isAvailable,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'].toString(),
      title: json['title'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      type: json['type'],
      categoryId: json['category_id'].toString(),
      sellerId: json['seller_id'].toString(),
      isAvailable: json['is_available'] ?? true,
    );
  }
}
