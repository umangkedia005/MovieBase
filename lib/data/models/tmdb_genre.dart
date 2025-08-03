import 'package:json_annotation/json_annotation.dart';

part 'tmdb_genre.g.dart';

@JsonSerializable()
class TmdbGenre {
  final int id;
  final String name;

  const TmdbGenre({
    required this.id,
    required this.name,
  });

  factory TmdbGenre.fromJson(Map<String, dynamic> json) =>
      _$TmdbGenreFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbGenreToJson(this);

  @override
  String toString() {
    return 'TmdbGenre(id: $id, name: $name)';
  }
}