class Movie {
  final int? id;
  final String title;
  final String year;
  final String genre;
  final String? imageUrl;

  Movie({
    this.id,
    required this.title,
    required this.year,
    required this.genre,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'genre': genre,
      'imageUrl': imageUrl,
    };
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int?,
      title: map['title'] as String,
      year: map['year'] as String,
      genre: map['genre'] as String,
      imageUrl: map['imageUrl'] as String?,
    );
  }

  @override
  String toString() {
    return 'Movie{id: $id, title: $title, year: $year, genre: $genre, imageUrl: $imageUrl}';
  }
}

