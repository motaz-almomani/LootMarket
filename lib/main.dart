import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'injection_container.dart' as di;
import 'presentation/blocs/auth/auth_cubit.dart';
import 'presentation/blocs/products/product_cubit.dart';
import 'presentation/blocs/orders/order_cubit.dart';
import 'presentation/blocs/ratings/rating_cubit.dart';
import 'presentation/blocs/trade/trade_room_cubit.dart';
import 'presentation/blocs/language/language_cubit.dart';
import 'presentation/pages/home/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // تأكيد اتصال Firestore
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  
  await di.init();

  // دالة مؤقتة لإضافة منتجات تجريبية إذا كانت قاعدة البيانات فارغة
  final firestore = di.sl<FirebaseFirestore>();
  final products = await firestore.collection('products').limit(1).get();
  if (products.docs.isEmpty) {
    await firestore.collection('products').add({
      'title': 'Dragon Lore AWP',
      'description': 'A rare sniper skin for CS2.',
      'price': 1200.0,
      'type': 'digital',
      'categoryId': 'Skins',
      'sellerId': 'admin',
      'isAvailable': true,
      'imageUrl': 'https://community.cloudflare.steamstatic.com/economy/image/-9a81dlWLwJ2UUGcVs_nsVtzdOEdtWwKGZZLQHTxDZ7I56KU0Zwwo4NUX4oFJZEHLbXH5ApeO4YmlhxYQknCRvCo04DEVlxkKgpot621FAR17PLfYQJD_9W7m5a0mvLwOq7cqWdQ-sJ0xOzA_I_vjFfkr0ZkZ2_0LITBclM7YV3X-1m9wu_u05C9v57OynNrs3Un7GeInRy_0B9SOfsv26K6S_Z9ag/360fx360f',
    });
    await firestore.collection('products').add({
      'title': 'Xbox Game Pass 3 Months',
      'description': 'Unlimited access to over 100 high-quality games.',
      'price': 29.99,
      'type': 'digital',
      'categoryId': 'Subscriptions',
      'sellerId': 'admin',
      'isAvailable': true,
      'imageUrl': 'https://m.media-amazon.com/images/I/61pS-f+w47L._AC_SL1500_.jpg',
    });
  }
  
  runApp(const LootMarketApp());
}

class LootMarketApp extends StatelessWidget {
  const LootMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<LanguageCubit>()),
        BlocProvider(create: (_) => di.sl<AuthCubit>()..checkAuthStatus()),
        BlocProvider(create: (_) => di.sl<ProductCubit>()..loadProducts()),
        BlocProvider(create: (_) => di.sl<OrderCubit>()),
        BlocProvider(create: (_) => di.sl<RatingCubit>()),
        BlocProvider(create: (_) => di.sl<TradeRoomCubit>()),
      ],
      child: BlocBuilder<LanguageCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: "LootMarket",
            theme: ThemeData.dark(),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
