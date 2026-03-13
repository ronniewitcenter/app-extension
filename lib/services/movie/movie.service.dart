import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/repositories/movie/movie.repository.dart';

class MovieService {
  MovieService._();
  static final MovieService _instance = MovieService._();
  static MovieService get instance => _instance;

  final _movieRepository = MovieRepository.instance;

  ///add new movie
  ///parameters: [String] title, [String] imageUrl, [DateTime] releaseDate, [String] contentType
  ///returns: void
  void addMovie({required String title, required String imageUrl, required DateTime releaseDate, String contentType = 'image/jpeg'}) {
    _movieRepository.create(Movie(title: title, imageUrl: imageUrl, releaseDate: releaseDate, contentType: contentType));
  }

  ///Get all movies
  ///returns: [List<Movie>]
  List<Movie> getAllMovies() {
    return _movieRepository.readAll();
  }

  ///Delete a movie and its image
  ///parameters: [int] id, [String] imagePath
  ///returns: void
  Future<void> deleteMovie(int id, String imagePath) async {
    return await _movieRepository.delete(id, imagePath);
  }

  ///Toggle movie like status
  ///parameters: [int] id, [bool] liked
  ///returns: void
  void toggleLike(int id, bool liked) {
    _movieRepository.toggleLike(id, liked);
  }
}
