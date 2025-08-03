import '../entities/movie.dart';
import '../entities/movie_details.dart';

abstract class MovieRepository {
  Future<List<Movie>> getTrendingMovies({int page = 1});
  Future<List<Movie>> getNowPlayingMovies({int page = 1});
  Future<MovieDetails> getMovieDetails(int movieId);
  Future<List<Movie>> searchMovies(String query, {int page = 1});
  Future<List<Movie>> getBookmarkedMovies();
  Future<void> bookmarkMovie(Movie movie);
  Future<void> removeBookmark(int movieId);
  Future<bool> isMovieBookmarked(int movieId);
  Future<void> clearCache();
  
  // Reactive streams
  Stream<List<Movie>> watchBookmarkedMovies();
  Stream<bool> watchBookmarkStatus(int movieId);
}