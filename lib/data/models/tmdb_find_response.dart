import 'package:json_annotation/json_annotation.dart';
import 'tmdb_movie.dart';

part 'tmdb_find_response.g.dart';

@JsonSerializable()
class TmdbFindResponse {
  @JsonKey(name: 'movie_results')
  final List<TmdbMovie> movieResults;
  @JsonKey(name: 'person_results')
  final List<dynamic> personResults;
  @JsonKey(name: 'tv_results')
  final List<dynamic> tvResults;
  @JsonKey(name: 'tv_episode_results')
  final List<dynamic> tvEpisodeResults;
  @JsonKey(name: 'tv_season_results')
  final List<dynamic> tvSeasonResults;

  const TmdbFindResponse({
    required this.movieResults,
    required this.personResults,
    required this.tvResults,
    required this.tvEpisodeResults,
    required this.tvSeasonResults,
  });

  factory TmdbFindResponse.fromJson(Map<String, dynamic> json) =>
      _$TmdbFindResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbFindResponseToJson(this);

  @override
  String toString() {
    return 'TmdbFindResponse(movieResults: ${movieResults.length})';
  }
}