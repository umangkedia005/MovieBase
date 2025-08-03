import '../../domain/repositories/movie_repository.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../datasources/remote_data_source.dart';
import '../datasources/local_data_source.dart';
import '../mappers/isar_movie_mapper.dart';
import '../../core/errors/app_error.dart';
import '../../core/services/logger_service.dart';

class MovieRepositoryImpl implements MovieRepository {
  final RemoteDataSource _remoteDataSource;
  final LocalDataSource _localDataSource;

  MovieRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<List<Movie>> getTrendingMovies({int page = 1}) async {
    try {
      // Try to fetch from network first
      final response = await _remoteDataSource.getTrendingMovies(page: page);
      
      // Convert to entities and cache them
      final movieEntities = response.results
          .map((tmdbMovie) => IsarMovieMapper.tmdbMovieToIsarMovie(tmdbMovie, 'trending'))
          .toList();
      
      await _localDataSource.cacheMovies(movieEntities, 'trending');
      
      // Convert to domain entities with bookmark status
      final movies = <Movie>[];
      for (final entity in movieEntities) {
        final isBookmarked = await _localDataSource.isMovieBookmarked(entity.movieId);
        movies.add(IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: isBookmarked));
      }
      
      return movies;
    } catch (error) {
      if (error is NetworkError || error is ApiError) {
        // Try to get cached data, but don't fail if cache is empty
        try {
          final cachedMovies = await _getCachedMoviesWithBookmarkStatus('trending');
          if (cachedMovies.isNotEmpty) {
            return cachedMovies;
          }
        } catch (cacheError) {
          // Ignore cache errors and throw the original network error
        }
        
        // If no cached data available, throw a more user-friendly error
        throw NetworkError(
          'Unable to load movies. Please check your internet connection and try again.',
          originalError: error,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    try {
      // Try to fetch from network first
      final response = await _remoteDataSource.getNowPlayingMovies(page: page);
      
      // Convert to entities and cache them
      final movieEntities = response.results
          .map((tmdbMovie) => IsarMovieMapper.tmdbMovieToIsarMovie(tmdbMovie, 'now_playing'))
          .toList();
      
      await _localDataSource.cacheMovies(movieEntities, 'now_playing');
      
      // Convert to domain entities with bookmark status
      final movies = <Movie>[];
      for (final entity in movieEntities) {
        final isBookmarked = await _localDataSource.isMovieBookmarked(entity.movieId);
        movies.add(IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: isBookmarked));
      }
      
      return movies;
    } catch (error) {
      if (error is NetworkError || error is ApiError) {
        // Try to get cached data, but don't fail if cache is empty
        try {
          final cachedMovies = await _getCachedMoviesWithBookmarkStatus('now_playing');
          if (cachedMovies.isNotEmpty) {
            return cachedMovies;
          }
        } catch (cacheError) {
          // Ignore cache errors and throw the original network error
        }
        
        // If no cached data available, throw a more user-friendly error
        throw NetworkError(
          'Unable to load movies. Please check your internet connection and try again.',
          originalError: error,
        );
      }
      rethrow;
    }
  }

  @override
  Future<MovieDetails> getMovieDetails(int movieId) async {
    LoggerService.info('Getting movie details for ID: $movieId', tag: 'Repository');
    
    try {
      // Try to fetch from network first
      LoggerService.info('Attempting to fetch movie details from network', tag: 'Repository');
      final tmdbDetails = await _remoteDataSource.getMovieDetails(movieId);
      LoggerService.info('Successfully fetched movie details from network: ${tmdbDetails.title}', tag: 'Repository');
      
      // Cache the movie details
      try {
        final detailsEntity = IsarMovieMapper.tmdbMovieDetailsToIsarMovieDetails(tmdbDetails);
        await _localDataSource.cacheMovieDetails(detailsEntity);
        LoggerService.info('Successfully cached movie details', tag: 'Repository');
      } catch (cacheError) {
        LoggerService.warning('Failed to cache movie details', tag: 'Repository', error: cacheError);
        // Continue even if caching fails
      }
      
      // Check bookmark status
      bool isBookmarked = false;
      try {
        isBookmarked = await _localDataSource.isMovieBookmarked(movieId);
        LoggerService.info('Bookmark status checked: $isBookmarked', tag: 'Repository');
      } catch (bookmarkError) {
        LoggerService.warning('Failed to check bookmark status, defaulting to false', tag: 'Repository', error: bookmarkError);
      }
      
      final movieDetails = IsarMovieMapper.tmdbMovieDetailsToMovieDetails(
        tmdbDetails,
        isBookmarked: isBookmarked,
      );
      
      LoggerService.info('Successfully created MovieDetails object', tag: 'Repository');
      return movieDetails;
      
    } catch (error, stackTrace) {
      LoggerService.error('Error fetching movie details from network', tag: 'Repository', error: error, stackTrace: stackTrace);
      
      if (error is NetworkError || error is ApiError) {
        // Try to get cached data, but provide better error if not available
        LoggerService.info('Attempting to get cached movie details', tag: 'Repository');
        try {
          final cachedDetails = await _getCachedMovieDetails(movieId);
          LoggerService.info('Successfully retrieved cached movie details', tag: 'Repository');
          return cachedDetails;
        } catch (cacheError, cacheStackTrace) {
          LoggerService.error('Failed to get cached movie details', tag: 'Repository', error: cacheError, stackTrace: cacheStackTrace);
          
          // If no cached data, throw a more user-friendly error
          final networkError = NetworkError(
            'Unable to load movie details. Please check your internet connection and try again.',
            originalError: error,
          );
          LoggerService.error('Throwing network error to user', tag: 'Repository', error: networkError);
          throw networkError;
        }
      }
      
      LoggerService.error('Rethrowing unexpected error', tag: 'Repository', error: error, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      // Try to fetch from network first
      final response = await _remoteDataSource.searchMovies(query, page: page);
      
      // Convert to domain entities with bookmark status
      final movies = <Movie>[];
      for (final tmdbMovie in response.results) {
        final isBookmarked = await _localDataSource.isMovieBookmarked(tmdbMovie.id);
        final isarMovie = IsarMovieMapper.tmdbMovieToIsarMovie(tmdbMovie, 'search');
        movies.add(IsarMovieMapper.isarMovieToMovie(isarMovie, isBookmarked: isBookmarked));
      }
      
      return movies;
    } catch (error) {
      if (error is NetworkError || error is ApiError) {
        // Try to search cached data, but don't fail if no results
        try {
          final cachedResults = await _searchCachedMovies(query);
          if (cachedResults.isNotEmpty) {
            return cachedResults;
          }
        } catch (cacheError) {
          // Ignore cache errors
        }
        
        // If no cached results, throw a more user-friendly error
        throw NetworkError(
          'Unable to search movies. Please check your internet connection and try again.',
          originalError: error,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<Movie>> getBookmarkedMovies() async {
    try {
      final bookmarkedEntities = await _localDataSource.getBookmarkedMovies();
      return bookmarkedEntities
          .map((entity) => IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: true))
          .toList();
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<void> bookmarkMovie(Movie movie) async {
    try {
      // First, ensure the movie is cached in the database
      final movieEntity = IsarMovieMapper.movieToIsarMovie(movie, 'bookmarked');
      await _localDataSource.cacheMovie(movieEntity);
      
      // Then add the bookmark
      await _localDataSource.bookmarkMovie(movie.id);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<void> removeBookmark(int movieId) async {
    try {
      await _localDataSource.removeBookmark(movieId);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<bool> isMovieBookmarked(int movieId) async {
    try {
      return await _localDataSource.isMovieBookmarked(movieId);
    } catch (error) {
      rethrow;
    }
  }

  // Reactive streams for bookmarks
  Stream<List<Movie>> watchBookmarkedMovies() async* {
    await for (final bookmarkedEntities in _localDataSource.watchBookmarkedMovies()) {
      yield bookmarkedEntities
          .map((entity) => IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: true))
          .toList();
    }
  }

  Stream<bool> watchBookmarkStatus(int movieId) {
    return _localDataSource.watchBookmarkStatus(movieId);
  }

  @override
  Future<void> clearCache() async {
    try {
      await _localDataSource.clearAllCache();
    } catch (error) {
      rethrow;
    }
  }

  // Helper methods
  Future<List<Movie>> _getCachedMoviesWithBookmarkStatus(String category) async {
    final cachedEntities = await _localDataSource.getCachedMovies(category);
    final movies = <Movie>[];
    
    for (final entity in cachedEntities) {
      final isBookmarked = await _localDataSource.isMovieBookmarked(entity.movieId);
      movies.add(IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: isBookmarked));
    }
    
    return movies;
  }

  Future<List<Movie>> _searchCachedMovies(String query) async {
    final cachedEntities = await _localDataSource.searchCachedMovies(query);
    final movies = <Movie>[];
    
    for (final entity in cachedEntities) {
      final isBookmarked = await _localDataSource.isMovieBookmarked(entity.movieId);
      movies.add(IsarMovieMapper.isarMovieToMovie(entity, isBookmarked: isBookmarked));
    }
    
    return movies;
  }

  Future<MovieDetails> _getCachedMovieDetails(int movieId) async {
    final cachedDetails = await _localDataSource.getCachedMovieDetails(movieId);
    final cachedMovie = await _localDataSource.getCachedMovie(movieId);
    
    if (cachedDetails == null || cachedMovie == null) {
      throw const CacheError('Movie details not found in cache');
    }
    
    final isBookmarked = await _localDataSource.isMovieBookmarked(movieId);
    
    return IsarMovieMapper.isarMovieDetailsToMovieDetails(
      cachedDetails,
      cachedMovie,
      isBookmarked: isBookmarked,
    );
  }
}