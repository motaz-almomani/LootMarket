import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/network/api_service.dart';
import 'trade_room_state.dart';

class TradeRoomCubit extends Cubit<TradeRoomState> {
  final ApiService apiService;
  WebSocketChannel? _channel;
  StreamSubscription? _streamSubscription;

  TradeRoomCubit(this.apiService) : super(TradeRoomInitial());

  // Connect to Real-time Chat via WebSocket
  Future<void> connectToRoom(String roomId) async {
    emit(TradeRoomLoading());
    try {
      // استخدام 10.0.2.2 ليعمل على المحاكي
      final wsUrl = 'ws://10.0.2.2:8000/api/v1/trades/ws/trade-room/$roomId';
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _streamSubscription = _channel!.stream.listen((data) {
        // Handle incoming message
      }, onError: (error) {
        emit(TradeRoomError("Connection lost: $error"));
      });

      // Initial load via API
      await loadMessages(roomId);
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  Future<void> loadMessages(String roomId) async {
    // محاكاة تحميل الرسائل القديمة
  }

  void sendMessage(String text) {
    if (_channel != null && text.isNotEmpty) {
      _channel!.sink.add(text);
    }
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    _channel?.sink.close();
    return super.close();
  }
}
