import 'package:json_annotation/json_annotation.dart';

part 'tmdb_production_country.g.dart';

@JsonSerializable()
class TmdbProductionCountry {
  @JsonKey(name: 'iso_3166_1')
  final String iso31661;
  final String name;

  const TmdbProductionCountry({
    required this.iso31661,
    required this.name,
  });

  factory TmdbProductionCountry.fromJson(Map<String, dynamic> json) =>
      _$TmdbProductionCountryFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbProductionCountryToJson(this);

  @override
  String toString() {
    return 'TmdbProductionCountry(iso31661: $iso31661, name: $name)';
  }
}