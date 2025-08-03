import '../repositories/movie_repository.dart';

class CheckBookmarkStatusUseCase {
  final MovieRepository _repository;

  CheckBookmarkStatusUseCase(this._repository);

  Future<bool> execute(int movieId) async {
    return await _repository.isMovieBookmarked(movieId);
  }
}