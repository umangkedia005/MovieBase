import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetBookmarkedMoviesUseCase {
  final MovieRepository _repository;

  GetBookmarkedMoviesUseCase(this._repository);

  Future<List<Movie>> execute() async {
    return await _repository.getBookmarkedMovies();
  }
}