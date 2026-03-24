import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/network/api_service.dart';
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
  final ApiService apiService;

  RatingCubit(this.apiService) : super(RatingInitial());

  // جلب ملخص تقييمات البائع والمراجعات الأخيرة
  Future<void> getSellerRatingDetails(String sellerId) async {
    emit(RatingLoading());
    try {
      // 1. جلب الملخص (المتوسط والعدد)
      final summaryRes = await apiService.get('/ratings/seller/$sellerId/summary');
      
      // 2. جلب المراجعات الأخيرة (سأفترض وجود هذا الرابط في الـ API)
      final reviewsRes = await apiService.get('/ratings/seller/$sellerId/ratings');
      
      final List<ReviewEntity> reviews = (reviewsRes.data as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();

      emit(SellerRatingInfoLoaded(
        averageRating: (summaryRes.data['average_rating'] as num).toDouble(),
        totalReviews: summaryRes.data['total_reviews'] as int,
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
  }) async {
    emit(RatingLoading());
    try {
      await apiService.post('/ratings/seller-rating/create', data: {
        'order_id': orderId,
        'seller_id': sellerId,
        'rating': rating,
        'comment': comment,
      });
      emit(RatingSuccess());
      // إعادة تحديث البيانات بعد الإرسال الناجح
      getSellerRatingDetails(sellerId);
    } catch (e) {
      emit(RatingError(e.toString()));
    }
  }
}
