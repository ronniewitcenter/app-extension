import 'package:movie_app/models/movie/movie.model.dart';
import 'package:movie_app/utils/db.util.dart';

class MovieRepository {
  MovieRepository._();
  static final MovieRepository _instance = MovieRepository._();
  static MovieRepository get instance => _instance;

  final _dbHelper = DBHelper.instance;


  ///Inserts a new movie object
  ///parameters: [Movie]
  ///returns: void
  void create(Movie movie){
    _dbHelper.create(movie.title, movie.imageUrl, movie.releaseDate);
  }
  
  ///Reads all movies
  ///returns: [List<Movie>]
  List<Movie> readAll(){
    final rows = _dbHelper.readAll();
    return rows.map((row) => Movie(
      id: row['id'] as int , 
      title: row['title'] as String, 
      imageUrl: row['image_url'] as String, 
      releaseDate: row['release_date'] as DateTime
    )).toList();
  }





}