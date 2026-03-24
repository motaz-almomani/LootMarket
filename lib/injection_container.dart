import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'core/network/api_service.dart';
import 'data/datasources/remote/auth_service.dart';
import 'data/datasources/remote/product_service.dart';
import 'data/datasources/remote/order_service.dart';
import 'domain/repositories/auth_repository.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'presentation/blocs/auth/auth_cubit.dart';
import 'presentation/blocs/products/product_cubit.dart';
import 'presentation/blocs/orders/order_cubit.dart';
import 'presentation/blocs/ratings/rating_cubit.dart';
import 'presentation/blocs/trade/trade_room_cubit.dart';
import 'presentation/blocs/language/language_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Presentation Layer - Cubits
  sl.registerFactory(() => AuthCubit(sl()));
  sl.registerFactory(() => ProductCubit(sl()));
  sl.registerFactory(() => OrderCubit(sl()));
  sl.registerFactory(() => RatingCubit(sl()));
  sl.registerFactory(() => TradeRoomCubit(sl()));
  sl.registerFactory(() => LanguageCubit());

  //! Domain Layer - Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  //! Data Layer - Sources & Services
  sl.registerLazySingleton(() => AuthService(sl()));
  sl.registerLazySingleton(() => ProductService(sl()));
  sl.registerLazySingleton(() => OrderService(sl()));

  //! Core Layer - Networking
  sl.registerLazySingleton(() => ApiService(sl()));

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  // تسجيل FirebaseAuth
  sl.registerLazySingleton(() => FirebaseAuth.instance);

  sl.registerLazySingleton(() => Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/api/v1',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  ));
}
