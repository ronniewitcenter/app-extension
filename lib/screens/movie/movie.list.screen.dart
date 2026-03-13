import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/models/movie/movie.model.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/screens/movie/movie.view.screen.dart';
import 'package:movie_app/services/movie/movie.service.dart';
import 'package:movie_app/states/movie/movie.state.dart';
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
      appBar: AppBar(title: const Text('Movies')),
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(onPressed: (){ _showAddDialog(context);}, child: const Icon(Icons.add),),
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
       return ListView.builder(
        itemCount: movies.length,
        itemBuilder: (context, index) => MovieCard(movie: movies[index], onTap: () => MovieViewScreen.push(context, movies[index])),
       );
     },
   );
  }
  
  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final imageUrlController = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Movie'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Movie title',
                    labelText: 'Title',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(
                    hintText: 'https://example.com/image.jpg',
                    labelText: 'Image URL',
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Release Date',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      selectedDate != null
                          ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'
                          : 'Select a date',
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isEmpty ||
                    imageUrlController.text.isEmpty ||
                    selectedDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                MovieService.instance.addMovie(
                  title: titleController.text,
                  imageUrl: imageUrlController.text,
                  releaseDate: selectedDate!,
                );
                MovieState.of(context).fetchMovies();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
