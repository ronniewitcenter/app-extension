import 'package:flutter/material.dart';
import 'package:movie_app/router.dart';
import 'package:movie_app/states/movie/movie.state.dart';
import 'package:movie_app/theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieState())
      ],
      child: MovieApp(),
    )
  );
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: buildMovieAppTheme(),
    );
  }
}