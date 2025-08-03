import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class BookmarkMovieUseCase {
  final MovieRepository _repository;

  BookmarkMovieUseCase(this._repository);

  Future<void> execute(Movie movie) async {
    return await _repository.bookmarkMovie(movie);
  }
}