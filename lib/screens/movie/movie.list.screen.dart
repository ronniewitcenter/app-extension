import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/screens/movie/movie.view.screen.dart';
import 'package:movie_app/widgets/common/page_wrapper.dart';
import 'package:movie_app/widgets/movie/card/movie.card.dart';

class MovieScreen extends StatelessWidget {
  static const String routeName = '/';

  static void push(BuildContext context) {
    context.push(routeName);
  }

  const MovieScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: PageWrapper(
          child: Column(
            children: [
              MovieCard(onTap: () => MovieViewScreen.push(context) )
            ],
          )
        ),
      ),
    );
  }
}