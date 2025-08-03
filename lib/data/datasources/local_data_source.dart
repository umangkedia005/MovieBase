import '../database/isar_service.dart';
import '../models/isar_movie.dart';
import '../../core/errors/app_error.dart';

class LocalDataSource {
  final IsarService _isarService;

  LocalDataSource(this._isarService);

  // Movies operations
  Future<void> cacheMovies(List<IsarMovie> movies, String category) async {
    try {
      // Clear existing movies in this category first
      await _isarService.clearMoviesByCategory(category);
      // Cache new movies
      await _isarService.cacheMovies(movies);
    } catch (error) {
      throw CacheError(
        'Failed to cache movies: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<void> cacheMovie(IsarMovie movie) async {
    try {
      await _isarService.cacheMovie(movie);
    } catch (error) {
      throw CacheError(
        'Failed to cache movie: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<List<IsarMovie>> getCachedMovies(String category) async {
    try {
      return await _isarService.getMoviesByCategory(category);
    } catch (error) {
      throw CacheError(
        'Failed to get cached movies: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<IsarMovie?> getCachedMovie(int movieId) async {
    try {
      return await _isarService.getMovieByMovieId(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to get cached movie: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<List<IsarMovie>> searchCachedMovies(String query) async {
    try {
      return await _isarService.searchMovies(query);
    } catch (error) {
      throw CacheError(
        'Failed to search cached movies: ${error.toString()}',
        originalError: error,
      );
    }
  }

  // Bookmarks operations
  Future<void> bookmarkMovie(int movieId) async {
    try {
      await _isarService.bookmarkMovie(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to bookmark movie: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<void> removeBookmark(int movieId) async {
    try {
      await _isarService.removeBookmark(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to remove bookmark: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<List<IsarMovie>> getBookmarkedMovies() async {
    try {
      return await _isarService.getBookmarkedMovies();
    } catch (error) {
      throw CacheError(
        'Failed to get bookmarked movies: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<bool> isMovieBookmarked(int movieId) async {
    try {
      return await _isarService.isMovieBookmarked(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to check bookmark status: ${error.toString()}',
        originalError: error,
      );
    }
  }

  // Reactive streams for bookmarks
  Stream<List<IsarMovie>> watchBookmarkedMovies() {
    try {
      return _isarService.watchBookmarkedMovies();
    } catch (error) {
      throw CacheError(
        'Failed to watch bookmarked movies: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Stream<bool> watchBookmarkStatus(int movieId) {
    try {
      return _isarService.watchBookmarkStatus(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to watch bookmark status: ${error.toString()}',
        originalError: error,
      );
    }
  }

  // Movie details operations
  Future<void> cacheMovieDetails(IsarMovieDetails movieDetails) async {
    try {
      await _isarService.cacheMovieDetails(movieDetails);
    } catch (error) {
      throw CacheError(
        'Failed to cache movie details: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<IsarMovieDetails?> getCachedMovieDetails(int movieId) async {
    try {
      return await _isarService.getMovieDetails(movieId);
    } catch (error) {
      throw CacheError(
        'Failed to get cached movie details: ${error.toString()}',
        originalError: error,
      );
    }
  }

  // Cache management
  Future<void> clearExpiredCache({Duration maxAge = const Duration(hours: 24)}) async {
    try {
      await _isarService.clearExpiredCache(maxAge: maxAge);
    } catch (error) {
      throw CacheError(
        'Failed to clear expired cache: ${error.toString()}',
        originalError: error,
      );
    }
  }

  Future<void> clearAllCache() async {
    try {
      await _isarService.clearAllCache();
    } catch (error) {
      throw CacheError(
        'Failed to clear all cache: ${error.toString()}',
        originalError: error,
      );
    }
  }
}