import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/models/movie/movie.model.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/screens/movie/movie.add.screen.dart';
import 'package:movie_app/screens/movie/movie.view.screen.dart';
import 'package:movie_app/states/movie/movie.state.dart';
import 'package:movie_app/widgets/movie/card/movie.card.dart';
import 'package:movie_app/widgets/movie/empty/movie.empty.dart';

class MovieScreen extends StatelessWidget {
  static const String routeName = '/';

  static void push(BuildContext context) {
    context.push(routeName);
  }

  const MovieScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movies')),
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => MovieAddScreen.push(context),
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget? _buildBody(BuildContext context) {
    //loading state
    if(MovieState.of(context).isLoading) return const Center(child: CircularProgressIndicator());
    //error state
    if(MovieState.of(context).error != null) {
      final error = MovieState.of(context).error!;
      return Center(
        child: Text(error, style: TextStyle(color: Colors.red),),
      );
    }

   return Selector<MovieState, List<Movie>>(
     selector: (context, state) => state.movies,
     builder: (context, movies, child) {
       // Empty state
       if(movies.isEmpty) {
         return const MovieEmpty();
       }

       return ListView.builder(
        itemCount: movies.length,
        itemBuilder: (context, index) => MovieCard(movie: movies[index], onTap: () => MovieViewScreen.push(context, movies[index])),
       );
     },
   );
  }
}
