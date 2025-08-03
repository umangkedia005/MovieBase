import 'package:json_annotation/json_annotation.dart';
import 'tmdb_movie.dart';

part 'tmdb_movie_response.g.dart';

@JsonSerializable()
class TmdbMovieResponse {
  final int page;
  final List<TmdbMovie> results;
  @JsonKey(name: 'total_pages')
  final int totalPages;
  @JsonKey(name: 'total_results')
  final int totalResults;

  const TmdbMovieResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory TmdbMovieResponse.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbMovieResponseToJson(this);

  @override
  String toString() {
    return 'TmdbMovieResponse(page: $page, results: ${results.length}, totalPages: $totalPages)';
  }
}