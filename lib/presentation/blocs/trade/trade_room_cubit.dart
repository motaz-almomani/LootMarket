import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_service.dart';
import 'trade_room_state.dart';

class TradeRoomCubit extends Cubit<TradeRoomState> {
  final ApiService apiService;
  WebSocketChannel? _channel;
  StreamSubscription? _streamSubscription;

  TradeRoomCubit(this.apiService) : super(TradeRoomInitial());

  // 1. Connect to Real-time Chat via WebSocket
  Future<void> connectToRoom(String roomId) async {
    emit(TradeRoomLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      
      final wsUrl = 'ws://127.0.0.1:8000/api/v1/trades/ws/trade-room/$roomId?token=$token';
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _streamSubscription = _channel!.stream.listen((data) {
        // Handle incoming message from websocket
        _handleNewMessage(data);
      }, onError: (error) {
        emit(TradeRoomError("Connection lost: $error"));
      });

      // Initial load via API
      await loadMessages(roomId);
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  // 2. Load Message History via API
  Future<void> loadMessages(String roomId) async {
    try {
      final response = await apiService.get('/trades/messages/$roomId');
      // Logic to parse and emit TradeRoomLoaded
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  // 3. Send Message via WebSocket
  void sendMessage(String text) {
    if (_channel != null && text.isNotEmpty) {
      final messageJson = jsonEncode({"message": text});
      _channel!.sink.add(messageJson);
      emit(TradeRoomMessageSent());
    }
  }

  // 4. Confirm Product Works (Buyer Only)
  Future<void> confirmProduct(String roomId) async {
    try {
      await apiService.post('/trades/confirm-product/$roomId');
      emit(const TradeRoomCompleted("Product confirmed. Trade closed."));
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  // 5. Open Dispute (Buyer or Seller)
  Future<void> openDispute(String roomId) async {
    try {
      await apiService.post('/trades/open-dispute/$roomId');
      // Logic to update UI status
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  void _handleNewMessage(dynamic data) {
    // Logic to add message to the current list and emit state
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    _channel?.sink.close();
    return super.close();
  }
}
