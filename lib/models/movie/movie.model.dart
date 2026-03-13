// ignore_for_file: unnecessary_this

class Movie {
  final int? id;
  final String title;
  final String imageUrl;
  final DateTime releaseDate;
  final bool liked;
  final String contentType;

  Movie(
    {
      this.id,
      required this.title,
      required this.imageUrl,
      required this.releaseDate,
      this.liked = false,
      this.contentType = 'image/jpeg',
    }
  );

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int,
      title: map['title'] as String,
      imageUrl: map['image_url'],
      releaseDate: DateTime.parse(map['release_date']),
      liked: (map['liked'] as int?) == 1 ? true : false,
      contentType: (map['content_type'] as String?) ?? 'image/jpeg',
    );
  }

  Map<String, dynamic> toMap(){
    return {
      'id':this.id,
      'title':this.title,
      'image_url': this.imageUrl,
      'release_date':this.releaseDate,
      'liked': liked ? 1 : 0,
      'content_type': contentType,
    };
  }
}