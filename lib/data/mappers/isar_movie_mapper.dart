import '../models/tmdb_movie.dart';
import '../models/tmdb_movie_details.dart';
import '../models/isar_movie.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/entities/genre.dart';
import '../../core/constants/api_constants.dart';

class IsarMovieMapper {
  // Convert TmdbMovie to IsarMovie for database storage
  static IsarMovie tmdbMovieToIsarMovie(TmdbMovie tmdbMovie, String category) {
    return IsarMovie()
      ..movieId = tmdbMovie.id
      ..title = tmdbMovie.title
      ..overview = tmdbMovie.overview
      ..posterPath = tmdbMovie.posterPath != null
          ? '${ApiConstants.imageBaseUrl}${ApiConstants.posterSize}${tmdbMovie.posterPath}'
          : null
      ..backdropPath = tmdbMovie.backdropPath != null
          ? '${ApiConstants.imageBaseUrl}${ApiConstants.backdropSize}${tmdbMovie.backdropPath}'
          : null
      ..releaseDate = tmdbMovie.releaseDate
      ..voteAverage = tmdbMovie.voteAverage
      ..genreIds = tmdbMovie.genreIds
      ..category = category
      ..cachedAt = DateTime.now();
  }

  // Convert IsarMovie to Movie domain entity
  static Movie isarMovieToMovie(IsarMovie isarMovie, {bool isBookmarked = false}) {
    return Movie(
      id: isarMovie.movieId,
      title: isarMovie.title,
      overview: isarMovie.overview,
      posterPath: isarMovie.posterPath,
      backdropPath: isarMovie.backdropPath,
      releaseDate: isarMovie.releaseDateParsed,
      voteAverage: isarMovie.voteAverage,
      genreIds: isarMovie.genreIds,
      isBookmarked: isBookmarked,
    );
  }

  // Convert Movie domain entity to IsarMovie
  static IsarMovie movieToIsarMovie(Movie movie, String category) {
    return IsarMovie()
      ..movieId = movie.id
      ..title = movie.title
      ..overview = movie.overview
      ..posterPath = movie.posterPath
      ..backdropPath = movie.backdropPath
      ..releaseDate = movie.releaseDate?.toIso8601String()
      ..voteAverage = movie.voteAverage
      ..genreIds = movie.genreIds
      ..category = category
      ..cachedAt = DateTime.now();
  }

  // Convert TmdbMovieDetails to IsarMovieDetails
  static IsarMovieDetails tmdbMovieDetailsToIsarMovieDetails(TmdbMovieDetails tmdbDetails) {
    final genres = tmdbDetails.genres.map((g) => IsarGenre()
      ..genreId = g.id
      ..name = g.name).toList();

    return IsarMovieDetails()
      ..movieId = tmdbDetails.id
      ..runtime = tmdbDetails.runtime
      ..status = tmdbDetails.status
      ..budget = tmdbDetails.budget
      ..revenue = tmdbDetails.revenue
      ..homepage = tmdbDetails.homepage
      ..tagline = tmdbDetails.tagline
      ..genres = genres
      ..productionCompanies = tmdbDetails.productionCompanies.map((c) => c.name).toList()
      ..productionCountries = tmdbDetails.productionCountries.map((c) => c.name).toList()
      ..spokenLanguages = tmdbDetails.spokenLanguages.map((l) => l.englishName).toList()
      ..cachedAt = DateTime.now();
  }

  // Convert TmdbMovieDetails to MovieDetails domain entity
  static MovieDetails tmdbMovieDetailsToMovieDetails(
    TmdbMovieDetails tmdbDetails, {
    bool isBookmarked = false,
  }) {
    return MovieDetails(
      id: tmdbDetails.id,
      title: tmdbDetails.title,
      overview: tmdbDetails.overview,
      posterPath: tmdbDetails.posterPath != null
          ? '${ApiConstants.imageBaseUrl}${ApiConstants.posterSize}${tmdbDetails.posterPath}'
          : null,
      backdropPath: tmdbDetails.backdropPath != null
          ? '${ApiConstants.imageBaseUrl}${ApiConstants.backdropSize}${tmdbDetails.backdropPath}'
          : null,
      releaseDate: _parseDate(tmdbDetails.releaseDate),
      voteAverage: tmdbDetails.voteAverage,
      genreIds: tmdbDetails.genres.map((g) => g.id).toList(),
      isBookmarked: isBookmarked,
      runtime: tmdbDetails.runtime,
      genres: tmdbDetails.genres.map((g) => Genre(id: g.id, name: g.name)).toList(),
      status: tmdbDetails.status,
      budget: tmdbDetails.budget,
      revenue: tmdbDetails.revenue,
      homepage: tmdbDetails.homepage,
      tagline: tmdbDetails.tagline,
      productionCompanies: tmdbDetails.productionCompanies.map((c) => c.name).toList(),
      productionCountries: tmdbDetails.productionCountries.map((c) => c.name).toList(),
      spokenLanguages: tmdbDetails.spokenLanguages.map((l) => l.englishName).toList(),
    );
  }

  // Convert IsarMovieDetails and IsarMovie to MovieDetails domain entity
  static MovieDetails isarMovieDetailsToMovieDetails(
    IsarMovieDetails isarDetails,
    IsarMovie isarMovie, {
    bool isBookmarked = false,
  }) {
    final genres = isarDetails.genres
        .map((g) => Genre(id: g.genreId, name: g.name))
        .toList();

    return MovieDetails(
      id: isarDetails.movieId,
      title: isarMovie.title,
      overview: isarMovie.overview,
      posterPath: isarMovie.posterPath,
      backdropPath: isarMovie.backdropPath,
      releaseDate: isarMovie.releaseDateParsed,
      voteAverage: isarMovie.voteAverage,
      genreIds: isarMovie.genreIds,
      isBookmarked: isBookmarked,
      runtime: isarDetails.runtime,
      genres: genres,
      status: isarDetails.status,
      budget: isarDetails.budget,
      revenue: isarDetails.revenue,
      homepage: isarDetails.homepage,
      tagline: isarDetails.tagline,
      productionCompanies: isarDetails.productionCompanies,
      productionCountries: isarDetails.productionCountries,
      spokenLanguages: isarDetails.spokenLanguages,
    );
  }

  // Convert MovieDetails domain entity to IsarMovieDetails
  static IsarMovieDetails movieDetailsToIsarMovieDetails(MovieDetails movieDetails) {
    final genres = movieDetails.genres.map((g) => IsarGenre()
      ..genreId = g.id
      ..name = g.name).toList();

    return IsarMovieDetails()
      ..movieId = movieDetails.id
      ..runtime = movieDetails.runtime
      ..status = movieDetails.status
      ..budget = movieDetails.budget
      ..revenue = movieDetails.revenue
      ..homepage = movieDetails.homepage
      ..tagline = movieDetails.tagline
      ..genres = genres
      ..productionCompanies = movieDetails.productionCompanies
      ..productionCountries = movieDetails.productionCountries
      ..spokenLanguages = movieDetails.spokenLanguages
      ..cachedAt = DateTime.now();
  }

  // Helper method to parse date strings
  static DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }
}