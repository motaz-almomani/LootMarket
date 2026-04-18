import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  
  await di.init();
  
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
