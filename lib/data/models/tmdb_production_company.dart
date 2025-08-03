import 'package:json_annotation/json_annotation.dart';

part 'tmdb_production_company.g.dart';

@JsonSerializable()
class TmdbProductionCompany {
  final int id;
  final String name;
  @JsonKey(name: 'logo_path')
  final String? logoPath;
  @JsonKey(name: 'origin_country')
  final String originCountry;

  const TmdbProductionCompany({
    required this.id,
    required this.name,
    this.logoPath,
    required this.originCountry,
  });

  factory TmdbProductionCompany.fromJson(Map<String, dynamic> json) =>
      _$TmdbProductionCompanyFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbProductionCompanyToJson(this);

  @override
  String toString() {
    return 'TmdbProductionCompany(id: $id, name: $name)';
  }
}