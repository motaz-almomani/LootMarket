import 'package:cloud_firestore/cloud_firestore.dart';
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
    super.imageUrl,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> json = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] ?? 'physical',
      categoryId: json['categoryId'] ?? '',
      sellerId: json['sellerId'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'type': type,
      'categoryId': categoryId,
      'sellerId': sellerId,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
    };
  }
}
