import 'package:stacked/stacked.dart';
import '../../../app/app.locator.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/usecases/get_trending_movies_usecase.dart';
import '../../../domain/usecases/get_now_playing_movies_usecase.dart';
import '../../../core/errors/error_handler.dart';

class HomeViewModel extends BaseViewModel {
  final _getTrendingMoviesUseCase = locator<GetTrendingMoviesUseCase>();
  final _getNowPlayingMoviesUseCase = locator<GetNowPlayingMoviesUseCase>();

  List<Movie> _trendingMovies = [];
  List<Movie> _nowPlayingMovies = [];
  String? _errorMessage;

  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  String? get errorMessage => _errorMessage;

  bool get hasTrendingMovies => _trendingMovies.isNotEmpty;
  bool get hasNowPlayingMovies => _nowPlayingMovies.isNotEmpty;
  bool get hasError => _errorMessage != null;

  Future<void> initialize() async {
    await loadMovies();
  }

  Future<void> loadMovies() async {
    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      // Load both trending and now playing movies concurrently
      final results = await Future.wait([
        _getTrendingMoviesUseCase.execute(),
        _getNowPlayingMoviesUseCase.execute(),
      ]);

      _trendingMovies = results[0];
      _nowPlayingMovies = results[1];
      
      notifyListeners();
    } catch (error) {
      final appError = ErrorHandler.handleError(error);
      _errorMessage = ErrorHandler.getUserFriendlyMessage(appError);
      
      // Don't show error if we have some cached data
      if (_trendingMovies.isEmpty && _nowPlayingMovies.isEmpty) {
        setError(error);
      }
    } finally {
      setBusy(false);
    }
  }

  Future<void> refreshMovies() async {
    await loadMovies();
  }

  void clearError() {
    _errorMessage = null;
    clearErrors();
    notifyListeners();
  }
}