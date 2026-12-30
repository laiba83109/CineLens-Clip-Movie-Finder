class Series {
  String backdropPath;
  String firstAirDate;
  List<int> genreIds;
  int id;
  String name;
  List<String> originCountry;
  String originalLanguage;
  String originalName;
  String overview;
  double popularity;
  String posterPath;
  double voteAverage;
  int voteCount;

  Series({
    required this.backdropPath,
    required this.firstAirDate,
    required this.genreIds,
    required this.id,
    required this.name,
    required this.originCountry,
    required this.originalLanguage,
    required this.originalName,
    required this.overview,
    required this.popularity,
    required this.posterPath,
    required this.voteAverage,
    required this.voteCount,
  });

  factory Series.fromJson(Map<String, dynamic> json) {
    return Series(
      backdropPath: json["backdrop_path"]?.toString() ?? "",
      firstAirDate: json["first_air_date"]?.toString() ?? "",
      genreIds: json["genre_ids"] is List
          ? List<int>.from(json["genre_ids"].map((x) => x as int))
          : <int>[],
      id: json["id"] as int? ?? 0,
      name: json["name"]?.toString() ?? "",
      originCountry: json["origin_country"] is List
          ? List<String>.from(json["origin_country"].map((x) => x.toString()))
          : <String>[],
      originalLanguage: json["original_language"]?.toString() ?? "",
      originalName: json["original_name"]?.toString() ?? "",
      overview: json["overview"]?.toString() ?? "",
      popularity: (json["popularity"] as num?)?.toDouble() ?? 0.0,
      posterPath: json["poster_path"]?.toString() ?? "",
      voteAverage: (json["vote_average"] as num?)?.toDouble() ?? 0.0,
      voteCount: json["vote_count"] as int? ?? 0,
    );
  }
}
