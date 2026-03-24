import 'package:flutter/material.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wallet"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: const [
            SizedBox(height: 40),
            Text(
              "Current Balance",
              style: TextStyle(fontSize: 18, color: Colors.white60),
            ),
            SizedBox(height: 10),
            Text(
              "\$120",
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.greenAccent),
            ),
            SizedBox(height: 40),
            Divider(color: Colors.white10),
          ],
        ),
      ),
    );
  }
}
