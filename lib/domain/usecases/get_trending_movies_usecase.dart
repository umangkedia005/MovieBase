import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetTrendingMoviesUseCase {
  final MovieRepository _repository;

  GetTrendingMoviesUseCase(this._repository);

  Future<List<Movie>> execute({int page = 1}) async {
    return await _repository.getTrendingMovies(page: page);
  }
}