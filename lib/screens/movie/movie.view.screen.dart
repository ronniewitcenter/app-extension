import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/services/movie/movie.service.dart';
import 'package:movie_app/states/movie/movie.state.dart';

class MovieViewScreen extends StatefulWidget {
  static const String routeName = '/movies/view';
  final Movie movie;

  static void push(BuildContext context, Movie movie) {
    context.push(routeName, extra: movie);
  }

  const MovieViewScreen({super.key, required this.movie});

  @override
  State<MovieViewScreen> createState() => _MovieViewScreenState();
}

class _MovieViewScreenState extends State<MovieViewScreen> {
  late bool _isLiked;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.movie.liked;
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
    });
    MovieService.instance.toggleLike(widget.movie.id!, _isLiked);
    MovieState.of(context).fetchMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movie Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Movie Poster
            Container(
              color: Theme.of(context).colorScheme.surfaceContainer,
              child: Image.file(
                File(widget.movie.imageUrl),
                height: 300,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 300,
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),

            // Movie Info
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    widget.movie.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 16),

                  // Release Date
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Released: ${_formatDate(widget.movie.releaseDate)}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Like Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _toggleLike,
                      icon: Icon(
                        _isLiked ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        _isLiked ? 'Liked' : 'Like',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLiked
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surfaceContainer,
                        foregroundColor: _isLiked
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}