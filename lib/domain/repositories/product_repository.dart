import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts({String? category, String? search});
  Future<Either<Failure, ProductEntity>> getProductDetails(String productId);
  Future<Either<Failure, void>> createProduct(ProductEntity product);
}
