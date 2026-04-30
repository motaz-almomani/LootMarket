import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  OrderRepositoryImpl({required this.firestore, required this.firebaseAuth});

  @override
  Future<Either<Failure, List<OrderEntity>>> getMyOrders() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("User not logged in"));

      final querySnapshot = await firestore
          .collection('orders')
          .where('buyerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      final orders = querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();

      return Right(orders);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createOrder(OrderEntity order) async {
    try {
      final model = OrderModel(
        id: order.id,
        buyerId: order.buyerId,
        totalAmount: order.totalAmount,
        status: order.status,
        createdAt: order.createdAt,
      );
      await firestore.collection('orders').add(model.toFirestore());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderStatus(String orderId, String status) async {
    try {
      await firestore.collection('orders').doc(orderId).update({'status': status});
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
