import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/utils/db.util.dart';
import 'package:movie_app/utils/upload_image.util.dart';

class MovieRepository {
  MovieRepository._();
  static final MovieRepository _instance = MovieRepository._();
  static MovieRepository get instance => _instance;

  final _dbHelper = DBHelper.instance;
  final _imageManager = ImageManager.instance;

  ///Inserts a new movie object
  ///parameters: [Movie]
  ///returns: void
  void create(Movie movie){
    _dbHelper.create(movie.title, movie.imageUrl, movie.releaseDate, contentType: movie.contentType);
  }

  ///Reads all movies
  ///returns: [List<Movie>]
  List<Movie> readAll(){
    final rows = _dbHelper.readAll();
    return rows.map((row) => Movie(
      id: row['id'] as int,
      title: row['title'] as String,
      imageUrl: row['image_url'] as String,
      releaseDate: DateTime.parse(row['release_date'] as String),
      liked: (row['liked'] as int?) == 1 ? true : false,
      contentType: (row['content_type'] as String?) ?? 'image/jpeg',
    )).toList();
  }

  ///Deletes a movie and its local image
  ///parameters: [int] id, [String] imagePath
  ///returns: void
  Future<void> delete(int id, String imagePath) async {
    _dbHelper.delete(id);
    if (_imageManager.isLocalImage(imagePath)) {
      await _imageManager.deleteImage(imagePath);
    }
  }

  ///Toggle movie like status
  ///parameters: [int] id, [bool] liked
  ///returns: void
  void toggleLike(int id, bool liked) {
    _dbHelper.toggleLike(id, liked);
  }
}
