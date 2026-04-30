import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'domain/repositories/auth_repository.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/product_repository.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/order_repository.dart';
import 'data/repositories/order_repository_impl.dart';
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
  sl.registerFactory(() => LanguageCubit(sl()));

  //! Domain Layer - Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
    firebaseAuth: sl(),
    firestore: sl(),
  ));
  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(
    firestore: sl(),
  ));
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(
    firestore: sl(),
    firebaseAuth: sl(),
  ));

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
}
