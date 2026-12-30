class Movie {
  String title;
  String backDropPath;
  String orignalTitle;
  String overview;
  String posterPath;
  String releaseDate;
  double voteAverage;

  Movie({
    required this.title,
    required this.backDropPath,
    required this.orignalTitle,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      title: json["title"]?.toString() ?? '',
      backDropPath: json["backdrop_path"]?.toString() ?? '',
      orignalTitle: json["original_title"]?.toString() ?? '',
      overview: json["overview"]?.toString() ?? '',
      posterPath: json["poster_path"]?.toString() ?? '',
      releaseDate: json["release_date"]?.toString() ?? '',
      voteAverage: (json["vote_average"] as num?)?.toDouble() ?? 0.0,
    );
  }
}
