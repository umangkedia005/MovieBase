import 'package:json_annotation/json_annotation.dart';
import 'tmdb_genre.dart';
import 'tmdb_production_company.dart';
import 'tmdb_production_country.dart';
import 'tmdb_spoken_language.dart';

part 'tmdb_movie_details.g.dart';

@JsonSerializable()
class TmdbMovieDetails {
  final int id;
  final String title;
  final String overview;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'release_date')
  final String? releaseDate;
  @JsonKey(name: 'vote_average')
  final double voteAverage;
  final List<TmdbGenre> genres;
  final int? runtime;
  final String? status;
  final int? budget;
  final int? revenue;
  final String? homepage;
  final String? tagline;
  @JsonKey(name: 'production_companies')
  final List<TmdbProductionCompany> productionCompanies;
  @JsonKey(name: 'production_countries')
  final List<TmdbProductionCountry> productionCountries;
  @JsonKey(name: 'spoken_languages')
  final List<TmdbSpokenLanguage> spokenLanguages;
  @JsonKey(name: 'vote_count')
  final int voteCount;
  final double popularity;
  @JsonKey(name: 'original_title')
  final String originalTitle;
  @JsonKey(name: 'original_language')
  final String originalLanguage;
  final bool adult;
  final bool video;
  @JsonKey(name: 'imdb_id')
  final String? imdbId;

  const TmdbMovieDetails({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    required this.voteAverage,
    required this.genres,
    this.runtime,
    this.status,
    this.budget,
    this.revenue,
    this.homepage,
    this.tagline,
    required this.productionCompanies,
    required this.productionCountries,
    required this.spokenLanguages,
    required this.voteCount,
    required this.popularity,
    required this.originalTitle,
    required this.originalLanguage,
    required this.adult,
    required this.video,
    this.imdbId,
  });

  factory TmdbMovieDetails.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbMovieDetailsToJson(this);

  @override
  String toString() {
    return 'TmdbMovieDetails(id: $id, title: $title, runtime: $runtime)';
  }
}