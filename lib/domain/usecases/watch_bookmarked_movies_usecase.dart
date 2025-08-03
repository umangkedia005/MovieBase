import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class WatchBookmarkedMoviesUseCase {
  final MovieRepository _repository;

  WatchBookmarkedMoviesUseCase(this._repository);

  Stream<List<Movie>> execute() {
    return _repository.watchBookmarkedMovies();
  }
}