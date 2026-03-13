import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/screens/movie/movie.add.screen.dart';
import 'package:movie_app/screens/movie/movie.list.screen.dart';
import 'package:movie_app/screens/movie/movie.view.screen.dart';
// import 'package:movie_app/screens/...';

// ── Global Navigator Key ────────────────────────────
final GlobalKey<NavigatorState> globalNavigatorKey = GlobalKey<NavigatorState>();
BuildContext get globalContext => globalNavigatorKey.currentContext!;

final router = GoRouter(
  navigatorKey: globalNavigatorKey,
  initialLocation: '/',
  debugLogDiagnostics: true,

  // ── Redirect Logic (Auth Guards) ──────────────────
  redirect: (context, state) {
    // final bool loggedIn = ... check auth state;
    // final bool isLoggingIn = state.matchedLocation == '/login';
    
    // if (!loggedIn && !isLoggingIn) return '/login';
    // if (loggedIn && isLoggingIn) return '/';
    return null;
  },

  routes: [
    GoRoute(
      path: MovieScreen.routeName,
      name: MovieScreen.routeName,
      builder: (context, state) => const MovieScreen(),
    ),    
    GoRoute(
      path: MovieAddScreen.routeName,
      name: MovieAddScreen.routeName,
      builder: (context, state) => const MovieAddScreen(),
    ),    
    GoRoute(
      path: MovieViewScreen.routeName,
      name: MovieViewScreen.routeName,
      builder: (context, state) => MovieViewScreen(movie: state.extra as Movie),
    ),    
  ],
);


