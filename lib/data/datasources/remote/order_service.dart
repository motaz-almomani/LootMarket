import '../../../core/network/api_service.dart';
import '../../models/order_model.dart';

class OrderService {
  final ApiService _apiService;

  OrderService(this._apiService);

  Future<List<dynamic>> getMyOrders() async {
    final response = await _apiService.get('/orders/');
    return response.data;
  }
}
