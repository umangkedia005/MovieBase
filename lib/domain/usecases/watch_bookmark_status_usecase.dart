import '../repositories/movie_repository.dart';

class WatchBookmarkStatusUseCase {
  final MovieRepository _repository;

  WatchBookmarkStatusUseCase(this._repository);

  Stream<bool> execute(int movieId) {
    return _repository.watchBookmarkStatus(movieId);
  }
}