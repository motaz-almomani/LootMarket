import 'package:equatable/equatable.dart';
import '../../../domain/entities/trade_room_entity.dart';
import '../../../domain/entities/trade_message_entity.dart';

abstract class TradeRoomState extends Equatable {
  const TradeRoomState();

  @override
  List<Object?> get props => [];
}

class TradeRoomInitial extends TradeRoomState {}

class TradeRoomLoading extends TradeRoomState {}

class TradeRoomLoaded extends TradeRoomState {
  final TradeRoomEntity room;
  final List<TradeMessageEntity> messages;

  const TradeRoomLoaded({required this.room, required this.messages});

  @override
  List<Object?> get props => [room, messages];
}

class TradeRoomMessageSent extends TradeRoomState {}

class TradeRoomError extends TradeRoomState {
  final String message;
  const TradeRoomError(this.message);

  @override
  List<Object?> get props => [message];
}

class TradeRoomCompleted extends TradeRoomState {
  final String message;
  const TradeRoomCompleted(this.message);

  @override
  List<Object?> get props => [message];
}
