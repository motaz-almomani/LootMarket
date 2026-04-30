import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/product_repository.dart';
import '../../../domain/entities/product_entity.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository productRepository;

  ProductCubit(this.productRepository) : super(ProductInitial());

  Future<void> loadProducts({String? category, String? search}) async {
    emit(ProductLoading());
    final result = await productRepository.getProducts(category: category, search: search);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (products) => emit(ProductsLoaded(products)),
    );
  }

  Future<void> addProduct(ProductEntity product) async {
    emit(ProductLoading());
    final result = await productRepository.createProduct(product);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (_) {
        loadProducts(); // إعادة تحميل المنتجات بعد الإضافة
      },
    );
  }
}
