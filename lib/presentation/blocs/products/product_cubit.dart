import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/datasources/remote/product_service.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductService productService;

  ProductCubit(this.productService) : super(ProductInitial());

  // تم تحديث الدالة لتدعم الفلترة والبحث
  Future<void> loadProducts({String? category, String? search}) async {
    emit(ProductLoading());
    try {
      final products = await productService.getProducts(category: category, search: search);
      emit(ProductsLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
