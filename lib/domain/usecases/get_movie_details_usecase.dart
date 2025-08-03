import '../entities/movie_details.dart';
import '../repositories/movie_repository.dart';

class GetMovieDetailsUseCase {
  final MovieRepository _repository;

  GetMovieDetailsUseCase(this._repository);

  Future<MovieDetails> execute(int movieId) async {
    return await _repository.getMovieDetails(movieId);
  }
}