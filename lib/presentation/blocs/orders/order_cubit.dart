import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/datasources/remote/order_service.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final OrderService orderService;

  OrderCubit(this.orderService) : super(OrderInitial());

  Future<void> loadOrders() async {
    emit(OrderLoading());
    try {
      final orders = await orderService.getMyOrders();
      // Logic for success
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
