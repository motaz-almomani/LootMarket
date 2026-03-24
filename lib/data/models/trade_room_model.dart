import '../../domain/entities/trade_room_entity.dart';
import '../../domain/entities/trade_message_entity.dart';

class TradeRoomModel extends TradeRoomEntity {
  const TradeRoomModel({
    required super.id,
    required super.orderId,
    required super.buyerId,
    required super.sellerId,
    required super.status,
    required super.createdAt,
  });

  factory TradeRoomModel.fromJson(Map<String, dynamic> json) {
    return TradeRoomModel(
      id: json['id'],
      orderId: json['order_id'],
      buyerId: json['buyer_id'],
      sellerId: json['seller_id'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class TradeMessageModel extends TradeMessageEntity {
  const TradeMessageModel({
    required super.id,
    required super.roomId,
    required super.senderId,
    required super.message,
    required super.messageType,
    required super.createdAt,
  });

  factory TradeMessageModel.fromJson(Map<String, dynamic> json) {
    return TradeMessageModel(
      id: json['id'],
      roomId: json['room_id'],
      senderId: json['sender_id'],
      message: json['message'],
      messageType: json['message_type'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
