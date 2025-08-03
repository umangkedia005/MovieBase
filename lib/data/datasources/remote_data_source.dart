import '../network/tmdb_api_service.dart';
import '../models/tmdb_movie_response.dart';
import '../models/tmdb_movie_details.dart';
import '../models/tmdb_find_response.dart';
import '../../core/errors/error_handler.dart';
import '../../core/constants/api_constants.dart';

class RemoteDataSource {
  final TmdbApiService _apiService;

  RemoteDataSource(this._apiService);

  Future<TmdbMovieResponse> getTrendingMovies({int page = 1}) async {
    try {
      return await _apiService.getTrendingMovies(
        ApiConstants.defaultIncludeAdult,
        false, // include_video
        ApiConstants.defaultLanguage,
        page,
        ApiConstants.trendingSortBy,
      );
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }

  Future<TmdbMovieResponse> getNowPlayingMovies({int page = 1}) async {
    try {
      return await _apiService.getNowPlayingMovies(
        ApiConstants.defaultIncludeAdult,
        ApiConstants.defaultLanguage,
        page,
      );
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }

  Future<TmdbMovieDetails> getMovieDetails(int movieId) async {
    try {
      return await _apiService.getMovieDetails(
        movieId,
        ApiConstants.defaultLanguage,
      );
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }

  Future<TmdbMovieResponse> searchMovies(String query, {int page = 1}) async {
    try {
      return await _apiService.searchMovies(
        query,
        ApiConstants.defaultIncludeAdult,
        ApiConstants.defaultLanguage,
        page,
      );
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }

  Future<TmdbFindResponse> findByExternalId(String externalId, String source) async {
    try {
      return await _apiService.findByExternalId(externalId, source);
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }

  Future<TmdbFindResponse> findByImdbId(String imdbId) async {
    try {
      return await _apiService.findByExternalId(imdbId, 'imdb_id');
    } catch (error) {
      throw ErrorHandler.handleError(error);
    }
  }
}