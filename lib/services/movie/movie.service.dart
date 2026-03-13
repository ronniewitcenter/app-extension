import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/repositories/movie/movie.repository.dart';

class MovieService {
  MovieService._();
  static final MovieService _instance = MovieService._();
  static MovieService get instance => _instance;

  final _movieRepository = MovieRepository.instance;

  ///add new movie 
  ///parameters: [String] title, [String] imageUrl, [DateTime] releaseDate
  ///returns: void
  void addMovie({required String title, required String imageUrl, required DateTime releaseDate}) {
    //We  can add business logic here

    _movieRepository.create(Movie(title: title, imageUrl: imageUrl, releaseDate: releaseDate));
  }

  ///
  List<Movie> getAllMovies() {
    //we can add business logic here

    return _movieRepository.readAll();
  }


}