import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final FirebaseFirestore firestore;

  ProductRepositoryImpl({required this.firestore});

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts({String? category, String? search}) async {
    try {
      Query query = firestore.collection('products');

      if (category != null && category != "All") {
        query = query.where('categoryId', isEqualTo: category);
      }

      final querySnapshot = await query.get();
      
      List<ProductEntity> products = querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();

      if (search != null && search.isNotEmpty) {
        products = products.where((p) => 
          p.title.toLowerCase().contains(search.toLowerCase()) || 
          p.description.toLowerCase().contains(search.toLowerCase())
        ).toList();
      }

      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductDetails(String productId) async {
    try {
      final doc = await firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        return Right(ProductModel.fromFirestore(doc));
      } else {
        return const Left(ServerFailure("Product not found"));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createProduct(ProductEntity product) async {
    try {
      final model = ProductModel(
        id: product.id,
        title: product.title,
        description: product.description,
        price: product.price,
        type: product.type,
        categoryId: product.categoryId,
        sellerId: product.sellerId,
        isAvailable: product.isAvailable,
        imageUrl: product.imageUrl,
      );
      await firestore.collection('products').add(model.toFirestore());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
