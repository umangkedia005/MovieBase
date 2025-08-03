import 'package:isar/isar.dart';

part 'isar_movie.g.dart';

@collection
class IsarMovie {
  Id id = Isar.autoIncrement;

  @Index()
  late int movieId;

  late String title;
  late String overview;
  String? posterPath;
  String? backdropPath;
  String? releaseDate;
  late double voteAverage;
  late List<int> genreIds;
  
  @Index()
  late String category; // 'trending', 'now_playing', 'search', 'bookmarked'
  
  @Index()
  late DateTime cachedAt;

  // Computed property for release date
  DateTime? get releaseDateParsed {
    if (releaseDate == null || releaseDate!.isEmpty) return null;
    try {
      return DateTime.parse(releaseDate!);
    } catch (e) {
      return null;
    }
  }

  // Helper method to check if movie is expired
  bool isExpired({Duration maxAge = const Duration(hours: 24)}) {
    return DateTime.now().difference(cachedAt) > maxAge;
  }
}

@collection
class IsarBookmark {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int movieId;

  late DateTime bookmarkedAt;
}

@collection
class IsarMovieDetails {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int movieId;

  int? runtime;
  String? status;
  int? budget;
  int? revenue;
  String? homepage;
  String? tagline;
  late List<IsarGenre> genres;
  late List<String> productionCompanies;
  late List<String> productionCountries;
  late List<String> spokenLanguages;
  
  @Index()
  late DateTime cachedAt;

  // Helper methods for formatting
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

  bool isExpired({Duration maxAge = const Duration(hours: 24)}) {
    return DateTime.now().difference(cachedAt) > maxAge;
  }
}

@embedded
class IsarGenre {
  late int genreId;
  late String name;
}