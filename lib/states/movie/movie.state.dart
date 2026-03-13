import 'package:flutter/material.dart';
import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/services/movie/movie.service.dart';
import 'package:provider/provider.dart';

class MovieState extends ChangeNotifier {
  final _movieService = MovieService.instance;
  //movie states
  //loading, error, movies loaded, current movie
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<Movie> _movies = [];
  List<Movie> get movies => _movies;

  Movie? _currentMovie;
  Movie? get currentMovie => _currentMovie;

  static MovieState of(BuildContext context) {
    return Provider.of<MovieState>(context, listen: false);
  }

  MovieState(){
    fetchMovies();
  }
  
  void fetchMovies() {
    _isLoading = true; notifyListeners();
    _movies = _movieService.getAllMovies();
    _isLoading = false; notifyListeners();
  }


}