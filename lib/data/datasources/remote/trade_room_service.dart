import '../../../core/network/api_service.dart';
import '../models/trade_room_model.dart';

class TradeRoomService {
  final ApiService _apiService;

  TradeRoomService(this._apiService);

  // 1. Create a new trade room for an order
  Future<TradeRoomModel> createTradeRoom(String orderId, String buyerId, String sellerId) async {
    final response = await _apiService.post('/trades/create', data: {
      'order_id': orderId,
      'buyer_id': buyerId,
      'seller_id': sellerId,
    });
    return TradeRoomModel.fromJson(response.data);
  }

  // 2. Get trade room details and status
  Future<TradeRoomModel> getTradeRoom(String roomId) async {
    final response = await _apiService.get('/trades/$roomId');
    return TradeRoomModel.fromJson(response.data);
  }

  // 3. Send a message to the trade room via REST (Backup for WebSocket)
  Future<TradeMessageModel> sendMessage(String roomId, String message) async {
    final response = await _apiService.post('/trades/send-message', data: {
      'room_id': roomId,
      'message': message,
      'message_type': 'text',
    });
    return TradeMessageModel.fromJson(response.data);
  }

  // 4. Buyer confirms product delivery
  Future<bool> confirmProduct(String roomId) async {
    final response = await _apiService.post('/trades/confirm-product/$roomId');
    return response.statusCode == 200;
  }

  // 5. Open a dispute for the trade
  Future<bool> openDispute(String roomId) async {
    final response = await _apiService.post('/trades/open-dispute/$roomId');
    return response.statusCode == 200;
  }
}
