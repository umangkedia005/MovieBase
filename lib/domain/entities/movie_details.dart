import 'movie.dart';
import 'genre.dart';

class MovieDetails extends Movie {
  final int? runtime;
  final List<Genre> genres;
  final String? status;
  final int? budget;
  final int? revenue;
  final String? homepage;
  final String? tagline;
  final List<String> productionCompanies;
  final List<String> productionCountries;
  final List<String> spokenLanguages;

  const MovieDetails({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.backdropPath,
    super.releaseDate,
    required super.voteAverage,
    required super.genreIds,
    super.isBookmarked = false,
    this.runtime,
    required this.genres,
    this.status,
    this.budget,
    this.revenue,
    this.homepage,
    this.tagline,
    this.productionCompanies = const [],
    this.productionCountries = const [],
    this.spokenLanguages = const [],
  });

  @override
  MovieDetails copyWith({
    int? id,
    String? title,
    String? overview,
    String? posterPath,
    String? backdropPath,
    DateTime? releaseDate,
    double? voteAverage,
    List<int>? genreIds,
    bool? isBookmarked,
    int? runtime,
    List<Genre>? genres,
    String? status,
    int? budget,
    int? revenue,
    String? homepage,
    String? tagline,
    List<String>? productionCompanies,
    List<String>? productionCountries,
    List<String>? spokenLanguages,
  }) {
    return MovieDetails(
      id: id ?? this.id,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      genreIds: genreIds ?? this.genreIds,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      runtime: runtime ?? this.runtime,
      genres: genres ?? this.genres,
      status: status ?? this.status,
      budget: budget ?? this.budget,
      revenue: revenue ?? this.revenue,
      homepage: homepage ?? this.homepage,
      tagline: tagline ?? this.tagline,
      productionCompanies: productionCompanies ?? this.productionCompanies,
      productionCountries: productionCountries ?? this.productionCountries,
      spokenLanguages: spokenLanguages ?? this.spokenLanguages,
    );
  }

  String get formattedRuntime {
    if (runtime == null) return 'N/A';
    final hours = runtime! ~/ 60;
    final minutes = runtime! % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String get formattedBudget {
    if (budget == null || budget == 0) return 'N/A';
    if (budget! >= 1000000) {
      return '\$${(budget! / 1000000).toStringAsFixed(1)}M';
    }
    return '\$${budget!.toString()}';
  }

  String get formattedRevenue {
    if (revenue == null || revenue == 0) return 'N/A';
    if (revenue! >= 1000000) {
      return '\$${(revenue! / 1000000).toStringAsFixed(1)}M';
    }
    return '\$${revenue!.toString()}';
  }

  @override
  String toString() {
    return 'MovieDetails(id: $id, title: $title, runtime: $runtime, genres: ${genres.length})';
  }
}