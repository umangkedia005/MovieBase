import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/isar_movie.dart';
import '../../core/services/logger_service.dart';

class IsarService {
  static IsarService? _instance;
  static Isar? _isar;

  IsarService._();

  static IsarService get instance {
    _instance ??= IsarService._();
    return _instance!;
  }

  Future<Isar> get database async {
    if (_isar != null) return _isar!;
    _isar = await _initDatabase();
    return _isar!;
  }

  Future<Isar> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    
    return await Isar.open(
      [
        IsarMovieSchema,
        IsarBookmarkSchema,
        IsarMovieDetailsSchema,
      ],
      directory: dir.path,
      name: 'movies_database',
    );
  }

  // Movies operations
  Future<void> cacheMovies(List<IsarMovie> movies) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarMovies.putAll(movies);
    });
  }

  Future<void> cacheMovie(IsarMovie movie) async {
    final isar = await database;
    await isar.writeTxn(() async {
      // Check if movie with same movieId and category already exists
      final existing = await isar.isarMovies
          .filter()
          .movieIdEqualTo(movie.movieId)
          .and()
          .categoryEqualTo(movie.category)
          .findFirst();
      
      if (existing != null) {
        // Update existing record with the same ID
        movie.id = existing.id;
      }
      
      await isar.isarMovies.put(movie);
    });
  }

  Future<List<IsarMovie>> getMoviesByCategory(String category) async {
    final isar = await database;
    return await isar.isarMovies
        .where()
        .categoryEqualTo(category)
        .sortByCachedAtDesc()
        .findAll();
  }

  Future<IsarMovie?> getMovieByMovieId(int movieId) async {
    final isar = await database;
    return await isar.isarMovies
        .where()
        .movieIdEqualTo(movieId)
        .findFirst();
  }

  Future<List<IsarMovie>> searchMovies(String query) async {
    final isar = await database;
    return await isar.isarMovies
        .filter()
        .titleContains(query, caseSensitive: false)
        .or()
        .overviewContains(query, caseSensitive: false)
        .sortByVoteAverageDesc()
        .findAll();
  }

  Future<void> clearMoviesByCategory(String category) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarMovies
          .where()
          .categoryEqualTo(category)
          .deleteAll();
    });
  }

  Future<void> deleteMovie(int movieId) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarMovies
          .where()
          .movieIdEqualTo(movieId)
          .deleteAll();
    });
  }

  // Bookmarks operations
  Future<void> bookmarkMovie(int movieId) async {
    final isar = await database;
    
    await isar.writeTxn(() async {
      // Check if bookmark already exists
      final existing = await isar.isarBookmarks
          .where()
          .movieIdEqualTo(movieId)
          .findFirst();
      
      if (existing == null) {
        // Only create new bookmark if it doesn't exist
        final bookmark = IsarBookmark()
          ..movieId = movieId
          ..bookmarkedAt = DateTime.now();
        await isar.isarBookmarks.put(bookmark);
      }
    });
  }

  Future<void> removeBookmark(int movieId) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarBookmarks
          .where()
          .movieIdEqualTo(movieId)
          .deleteAll();
    });
  }

  Future<List<IsarMovie>> getBookmarkedMovies() async {
    final isar = await database;
    
    // Get all bookmarks
    final bookmarks = await isar.isarBookmarks
        .where()
        .sortByBookmarkedAtDesc()
        .findAll();
    
    LoggerService.info('Found ${bookmarks.length} bookmarks in database', tag: 'IsarService');
    
    // Get movies for each bookmark
    final movies = <IsarMovie>[];
    for (final bookmark in bookmarks) {
      LoggerService.info('Looking for movie with ID: ${bookmark.movieId}', tag: 'IsarService');
      final movie = await getMovieByMovieId(bookmark.movieId);
      if (movie != null) {
        LoggerService.info('Found movie: ${movie.title}', tag: 'IsarService');
        movies.add(movie);
      } else {
        LoggerService.warning('Movie not found for bookmark ID: ${bookmark.movieId}, removing orphaned bookmark', tag: 'IsarService');
        // If movie is not found, remove the orphaned bookmark
        await removeBookmark(bookmark.movieId);
      }
    }
    
    LoggerService.info('Returning ${movies.length} bookmarked movies', tag: 'IsarService');
    return movies;
  }

  // Reactive bookmark watching
  Stream<List<IsarMovie>> watchBookmarkedMovies() async* {
    final isar = await database;
    
    await for (final _ in isar.isarBookmarks.watchLazy()) {
      yield await getBookmarkedMovies();
    }
  }

  Stream<bool> watchBookmarkStatus(int movieId) async* {
    final isar = await database;
    
    await for (final _ in isar.isarBookmarks.where().movieIdEqualTo(movieId).watchLazy()) {
      yield await isMovieBookmarked(movieId);
    }
  }

  Future<bool> isMovieBookmarked(int movieId) async {
    final isar = await database;
    final bookmark = await isar.isarBookmarks
        .where()
        .movieIdEqualTo(movieId)
        .findFirst();
    return bookmark != null;
  }

  Future<List<IsarBookmark>> getAllBookmarks() async {
    final isar = await database;
    return await isar.isarBookmarks
        .where()
        .sortByBookmarkedAtDesc()
        .findAll();
  }

  // Movie details operations
  Future<void> cacheMovieDetails(IsarMovieDetails movieDetails) async {
    final isar = await database;
    await isar.writeTxn(() async {
      // First check if movie details already exist
      final existing = await isar.isarMovieDetails
          .where()
          .movieIdEqualTo(movieDetails.movieId)
          .findFirst();
      
      if (existing != null) {
        // Update existing record with the same ID
        movieDetails.id = existing.id;
      }
      
      await isar.isarMovieDetails.put(movieDetails);
    });
  }

  Future<IsarMovieDetails?> getMovieDetails(int movieId) async {
    final isar = await database;
    return await isar.isarMovieDetails
        .where()
        .movieIdEqualTo(movieId)
        .findFirst();
  }

  Future<void> deleteMovieDetails(int movieId) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarMovieDetails
          .where()
          .movieIdEqualTo(movieId)
          .deleteAll();
    });
  }

  // Cache management
  Future<void> clearExpiredCache({Duration maxAge = const Duration(hours: 24)}) async {
    final isar = await database;
    final expiredTime = DateTime.now().subtract(maxAge);
    
    await isar.writeTxn(() async {
      // Clear expired movies
      await isar.isarMovies
          .where()
          .cachedAtLessThan(expiredTime)
          .deleteAll();
      
      // Clear expired movie details
      await isar.isarMovieDetails
          .where()
          .cachedAtLessThan(expiredTime)
          .deleteAll();
    });
  }

  Future<void> clearAllCache() async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.isarMovies.clear();
      await isar.isarMovieDetails.clear();
      // Don't clear bookmarks as they should persist
    });
  }

  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }

  // Statistics and utility methods
  Future<int> getTotalMoviesCount() async {
    final isar = await database;
    return await isar.isarMovies.count();
  }

  Future<int> getBookmarksCount() async {
    final isar = await database;
    return await isar.isarBookmarks.count();
  }

  Future<Map<String, int>> getMovieCountByCategory() async {
    final isar = await database;
    final movies = await isar.isarMovies.where().findAll();
    
    final counts = <String, int>{};
    for (final movie in movies) {
      counts[movie.category] = (counts[movie.category] ?? 0) + 1;
    }
    
    return counts;
  }
}