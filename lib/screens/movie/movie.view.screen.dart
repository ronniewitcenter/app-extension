import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/models/movie/movie.model.dart';

class MovieViewScreen extends StatelessWidget {
  static const String routeName = '/movies/view';
  final Movie movie;

  static void push(BuildContext context, Movie movie) {
    context.push(routeName, extra: movie);
  }

  const MovieViewScreen({super.key, required this.movie});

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