import 'package:json_annotation/json_annotation.dart';

part 'tmdb_spoken_language.g.dart';

@JsonSerializable()
class TmdbSpokenLanguage {
  @JsonKey(name: 'english_name')
  final String englishName;
  @JsonKey(name: 'iso_639_1')
  final String iso6391;
  final String name;

  const TmdbSpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  factory TmdbSpokenLanguage.fromJson(Map<String, dynamic> json) =>
      _$TmdbSpokenLanguageFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbSpokenLanguageToJson(this);

  @override
  String toString() {
    return 'TmdbSpokenLanguage(englishName: $englishName, iso6391: $iso6391)';
  }
}