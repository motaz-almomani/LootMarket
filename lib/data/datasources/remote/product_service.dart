import '../../../core/network/api_service.dart';
import '../../models/product_model.dart';

class ProductService {
  final ApiService _apiService;

  ProductService(this._apiService);

  // جلب قائمة المنتجات مع الفلترة
  Future<List<ProductModel>> getProducts({int skip = 0, int limit = 100}) async {
    final response = await _apiService.get('/products', queryParameters: {
      'skip': skip,
      'limit': limit,
    });
    
    return (response.data as List)
        .map((product) => ProductModel.fromJson(product))
        .toList();
  }

  // إضافة منتج جديد (رقمي أو مادي)
  Future<ProductModel> createProduct(Map<String, dynamic> productData) async {
    final response = await _apiService.post('/products', data: productData);
    return ProductModel.fromJson(response.data);
  }

  // جلب تفاصيل منتج معين
  Future<ProductModel> getProductDetails(String productId) async {
    final response = await _apiService.get('/products/$productId');
    return ProductModel.fromJson(response.data);
  }
}
