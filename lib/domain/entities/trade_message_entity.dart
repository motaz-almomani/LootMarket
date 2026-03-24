import 'package:equatable/equatable.dart';

class TradeMessageEntity extends Equatable {
  final String id;
  final String senderId;
  final String message;
  final DateTime timestamp;

  const TradeMessageEntity({
    required this.id,
    required this.senderId,
    required this.message,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, senderId, message, timestamp];
}
