import '../../../core/network/api_service.dart';
import '../../models/product_model.dart';

class ProductService {
  final ApiService _apiService;

  ProductService(this._apiService);

  // جلب المنتجات مع دعم الفلترة والبحث
  Future<List<ProductModel>> getProducts({String? category, String? search}) async {
    final response = await _apiService.get('/products', queryParameters: {
      if (category != null && category != "All") 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    
    return (response.data as List)
        .map((product) => ProductModel.fromJson(product))
        .toList();
  }

  Future<ProductModel> createProduct(Map<String, dynamic> productData) async {
    final response = await _apiService.post('/products', data: productData);
    return ProductModel.fromJson(response.data);
  }

  Future<ProductModel> getProductDetails(String productId) async {
    final response = await _apiService.get('/products/$productId');
    return ProductModel.fromJson(response.data);
  }
}
