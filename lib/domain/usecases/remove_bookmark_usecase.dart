import '../repositories/movie_repository.dart';

class RemoveBookmarkUseCase {
  final MovieRepository _repository;

  RemoveBookmarkUseCase(this._repository);

  Future<void> execute(int movieId) async {
    return await _repository.removeBookmark(movieId);
  }
}