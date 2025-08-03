import 'dart:async';
import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class SearchMoviesUseCase {
  final MovieRepository _repository;
  Timer? _debounceTimer;

  SearchMoviesUseCase(this._repository);

  Future<List<Movie>> execute(String query, {int page = 1}) async {
    if (query.trim().isEmpty) {
      return [];
    }
    return await _repository.searchMovies(query.trim(), page: page);
  }

  // Debounced search for real-time search functionality
  void executeDebounced(
    String query, {
    int page = 1,
    Duration delay = const Duration(milliseconds: 500),
    required Function(List<Movie>) onResult,
    required Function(dynamic) onError,
  }) {
    _debounceTimer?.cancel();
    
    if (query.trim().isEmpty) {
      onResult([]);
      return;
    }

    _debounceTimer = Timer(delay, () async {
      try {
        final result = await execute(query, page: page);
        onResult(result);
      } catch (error) {
        onError(error);
      }
    });
  }

  void cancelDebounce() {
    _debounceTimer?.cancel();
  }

  void dispose() {
    _debounceTimer?.cancel();
  }
}