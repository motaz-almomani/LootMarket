import '../../../core/network/api_service.dart';

class OrderService {
  final ApiService _apiService;

  OrderService(this._apiService);

  Future<List<dynamic>> getMyOrders() async {
    final response = await _apiService.get('/orders/');
    return response.data;
  }
}
