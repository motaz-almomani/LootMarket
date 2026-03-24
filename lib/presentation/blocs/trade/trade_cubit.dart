import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/network/api_service.dart';

// States
abstract class TradeState extends Equatable {
  const TradeState();
  @override
  List<Object?> get props => [];
}

class TradeInitial extends TradeState {}
class TradeLoading extends TradeState {}
class TradeLoaded extends TradeState {
  final List<dynamic> messages;
  const TradeLoaded(this.messages);
}
class TradeError extends TradeState {
  final String message;
  const TradeError(this.message);
}

// Cubit
class TradeCubit extends Cubit<TradeState> {
  final ApiService apiService;
  WebSocketChannel? _channel;

  TradeCubit(this.apiService) : super(TradeInitial());

  // Connect to Real-time Chat
  void connectToRoom(String roomId) {
    _channel = WebSocketChannel.connect(
      Uri.parse("ws://127.0.0.1:8000/ws/trade/$roomId"),
    );

    _channel!.stream.listen((message) {
      // Logic to add message to local list and emit state
    });
  }

  // Confirm Product Works
  Future<void> confirmProduct(String roomId) async {
    emit(TradeLoading());
    try {
      await apiService.post('/trades/rooms/$roomId/confirm');
      // Update state to completed
    } catch (e) {
      emit(TradeError(e.toString()));
    }
  }

  // Open Dispute
  Future<void> openDispute(String roomId) async {
    try {
      await apiService.post('/trades/rooms/$roomId/dispute');
    } catch (e) {
      emit(TradeError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _channel?.sink.close();
    return super.close();
  }
}
