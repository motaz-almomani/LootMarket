import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final double price;
  final String type; // digital or physical
  final String categoryId;
  final String sellerId;
  final bool isAvailable;
  final String? imageUrl;

  const ProductEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.type,
    required this.categoryId,
    required this.sellerId,
    required this.isAvailable,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, title, description, price, type, categoryId, sellerId, isAvailable, imageUrl];
}
