import 'package:equatable/equatable.dart';

class TradeRoomEntity extends Equatable {
  final String id;
  final String orderId;
  final String buyerId;
  final String sellerId;
  final String status;

  const TradeRoomEntity({
    required this.id,
    required this.orderId,
    required this.buyerId,
    required this.sellerId,
    required this.status,
  });

  @override
  List<Object?> get props => [id, orderId, buyerId, sellerId, status];
}
