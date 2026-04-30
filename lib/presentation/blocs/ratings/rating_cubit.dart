import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../domain/entities/review_entity.dart';
import '../../../data/models/review_model.dart';

abstract class RatingState extends Equatable {
  const RatingState();
  @override
  List<Object?> get props => [];
}

class RatingInitial extends RatingState {}
class RatingLoading extends RatingState {}
class RatingSuccess extends RatingState {}
class SellerRatingInfoLoaded extends RatingState {
  final double averageRating;
  final int totalReviews;
  final List<ReviewEntity> recentReviews;

  const SellerRatingInfoLoaded({
    required this.averageRating,
    required this.totalReviews,
    required this.recentReviews,
  });

  @override
  List<Object?> get props => [averageRating, totalReviews, recentReviews];
}
class RatingError extends RatingState {
  final String message;
  const RatingError(this.message);
  @override
  List<Object?> get props => [message];
}

class RatingCubit extends Cubit<RatingState> {
  final FirebaseFirestore firestore;

  RatingCubit(this.firestore) : super(RatingInitial());

  // جلب ملخص تقييمات البائع والمراجعات الأخيرة
  Future<void> getSellerRatingDetails(String sellerId) async {
    emit(RatingLoading());
    try {
      final reviewsSnapshot = await firestore
          .collection('ratings')
          .where('sellerId', isEqualTo: sellerId)
          .orderBy('createdAt', descending: true)
          .get();

      final List<ReviewEntity> reviews = reviewsSnapshot.docs
          .map((doc) => ReviewModel.fromFirestore(doc))
          .toList();

      double average = 0;
      if (reviews.isNotEmpty) {
        double sum = reviews.fold(0, (prev, element) => prev + element.rating);
        average = sum / reviews.length;
      }

      emit(SellerRatingInfoLoaded(
        averageRating: average,
        totalReviews: reviews.length,
        recentReviews: reviews,
      ));
    } catch (e) {
      emit(RatingError(e.toString()));
    }
  }

  // إرسال تقييم جديد للبائع
  Future<void> submitSellerRating({
    required String orderId,
    required String sellerId,
    required int rating,
    required String comment,
    required String buyerId,
  }) async {
    emit(RatingLoading());
    try {
      await firestore.collection('ratings').add({
        'orderId': orderId,
        'sellerId': sellerId,
        'buyerId': buyerId,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });
      emit(RatingSuccess());
      getSellerRatingDetails(sellerId);
    } catch (e) {
      emit(RatingError(e.toString()));
    }
  }
}
