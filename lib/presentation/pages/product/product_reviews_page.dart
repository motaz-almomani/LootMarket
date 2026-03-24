import 'package:flutter/material.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Reviews")),

      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index){

          return ListTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: const Text("Great seller!"),
            subtitle: const Text("Very fast delivery"),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.rate_review),
      ),
    );
  }
}
