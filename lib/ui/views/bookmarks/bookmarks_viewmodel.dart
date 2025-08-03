import 'dart:async';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../app/app.locator.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/usecases/get_bookmarked_movies_usecase.dart';
import '../../../domain/usecases/watch_bookmarked_movies_usecase.dart';
import '../../../domain/usecases/remove_bookmark_usecase.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/services/share_service.dart';

class BookmarksViewModel extends BaseViewModel {
  final _getBookmarkedMoviesUseCase = locator<GetBookmarkedMoviesUseCase>();
  final _watchBookmarkedMoviesUseCase = locator<WatchBookmarkedMoviesUseCase>();
  final _removeBookmarkUseCase = locator<RemoveBookmarkUseCase>();
  final _snackbarService = locator<SnackbarService>();
  final _shareService = locator<ShareService>();

  List<Movie> _bookmarkedMovies = [];
  String? _errorMessage;
  StreamSubscription<List<Movie>>? _bookmarksSubscription;

  List<Movie> get bookmarkedMovies => _bookmarkedMovies;
  String? get errorMessage => _errorMessage;
  bool get hasBookmarks => _bookmarkedMovies.isNotEmpty;
  @override
  bool get hasError => _errorMessage != null;
  bool get showEmptyState => !isBusy && !hasBookmarks && !hasError;

  Future<void> initialize() async {
    await _setupBookmarksStream();
  }

  Future<void> _setupBookmarksStream() async {
    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      // Cancel any existing subscription
      await _bookmarksSubscription?.cancel();
      
      // Set up reactive stream for bookmarks
      _bookmarksSubscription = _watchBookmarkedMoviesUseCase.execute().listen(
        (movies) {
          _bookmarkedMovies = movies;
          LoggerService.info('Received ${movies.length} bookmarked movies from stream', tag: 'BookmarksViewModel');
          setBusy(false);
          notifyListeners();
        },
        onError: (error) {
          _errorMessage = ErrorHandler.getUserFriendlyMessage(
            ErrorHandler.handleError(error),
          );
          LoggerService.error('Error in bookmarks stream', tag: 'BookmarksViewModel', error: error);
          setBusy(false);
          setError(error);
        },
      );
      
      LoggerService.info('Bookmarks stream setup successfully', tag: 'BookmarksViewModel');
    } catch (error) {
      _errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      LoggerService.error('Error setting up bookmarks stream', tag: 'BookmarksViewModel', error: error);
      setBusy(false);
      setError(error);
    }
  }

  Future<void> loadBookmarkedMovies() async {
    // This method is kept for manual refresh if needed
    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      _bookmarkedMovies = await _getBookmarkedMoviesUseCase.execute();
      LoggerService.info('Loaded ${_bookmarkedMovies.length} bookmarked movies', tag: 'BookmarksViewModel');
      notifyListeners();
    } catch (error) {
      _errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      LoggerService.error('Error loading bookmarks', tag: 'BookmarksViewModel', error: error);
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  Future<void> removeBookmark(Movie movie) async {
    setBusyForObject(movie.id, true);

    try {
      await _removeBookmarkUseCase.execute(movie.id);
      
      // No need to manually remove from list - the stream will update automatically
      _snackbarService.showSnackbar(
        message: 'Removed "${movie.title}" from bookmarks',
        duration: const Duration(seconds: 2),
      );
      
      LoggerService.info('Successfully removed bookmark for movie: ${movie.title}', tag: 'BookmarksViewModel');
    } catch (error) {
      final errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      _snackbarService.showSnackbar(
        message: 'Failed to remove bookmark: $errorMessage',
        duration: const Duration(seconds: 3),
      );
      LoggerService.error('Failed to remove bookmark', tag: 'BookmarksViewModel', error: error);
      setErrorForObject(movie.id, error);
    } finally {
      setBusyForObject(movie.id, false);
    }
  }

  Future<void> refreshBookmarks() async {
    // With reactive streams, manual refresh is less needed, but kept for pull-to-refresh
    await _setupBookmarksStream();
  }

  void clearError() {
    _errorMessage = null;
    clearErrors();
    notifyListeners();
  }

  Future<void> shareBookmarks() async {
    try {
      await _shareService.shareBookmarks();
      LoggerService.info('Successfully shared bookmarks', tag: 'BookmarksViewModel');
    } catch (error) {
      LoggerService.error('Share bookmarks error', tag: 'BookmarksViewModel', error: error);
    }
  }

  @override
  void dispose() {
    _bookmarksSubscription?.cancel();
    super.dispose();
  }
}