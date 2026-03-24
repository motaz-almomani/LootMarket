import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  final String id;
  final String buyerId;
  final double totalAmount;
  final String status;
  final DateTime createdAt;

  const OrderEntity({
    required this.id,
    required this.buyerId,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, buyerId, totalAmount, status, createdAt];
}
