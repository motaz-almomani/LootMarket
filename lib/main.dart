import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'firebase_options.dart';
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
  
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseInitialized = true;
  } catch (e) {
    debugPrint("Firebase initialization error: $e");
  }
  
  await di.init();
  
  runApp(LootMarketApp(firebaseInitialized: firebaseInitialized));
}

class LootMarketApp extends StatelessWidget {
  final bool firebaseInitialized;
  const LootMarketApp({super.key, required this.firebaseInitialized});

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
            // لا نضيق الـ Observer إلا إذا تم تهيئة Firebase بنجاح
            navigatorObservers: firebaseInitialized 
                ? [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)] 
                : [],
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
