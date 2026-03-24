import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  final String id;
  final String orderId;
  final String userId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const ReviewEntity({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, orderId, userId, rating, comment, createdAt];
}
