import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart'; // المسار الجديد للملف المولد
import '../product/product_list_page.dart';
import '../seller/sell_product_page.dart';
import '../orders/orders_page.dart';
import '../profile/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  final pages = const [
    ProductListPage(),
    SellProductPage(),
    OrdersPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    // استدعاء نصوص الترجمة
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.store), label: l10n.market),
          BottomNavigationBarItem(icon: const Icon(Icons.add_box), label: l10n.sell),
          BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag), label: l10n.orders),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: l10n.profile),
        ],
      ),
    );
  }
}
