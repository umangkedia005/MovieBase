import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetNowPlayingMoviesUseCase {
  final MovieRepository _repository;

  GetNowPlayingMoviesUseCase(this._repository);

  Future<List<Movie>> execute({int page = 1}) async {
    return await _repository.getNowPlayingMovies(page: page);
  }
}