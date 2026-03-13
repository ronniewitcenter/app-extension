import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MovieViewScreen extends StatelessWidget {
  static const String routeName = '/movies/view';

  static void push(BuildContext context) {
    context.push(routeName);
  }

  const MovieViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('View Movie')),
      body: const Center(
        child: Text('MovieViewScreen'),
      ),
    );
  }
}