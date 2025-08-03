import 'dart:async';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../app/app.locator.dart';
import '../../../domain/entities/movie_details.dart';
import '../../../domain/usecases/get_movie_details_usecase.dart';
import '../../../domain/usecases/bookmark_movie_usecase.dart';
import '../../../domain/usecases/remove_bookmark_usecase.dart';
import '../../../domain/usecases/check_bookmark_status_usecase.dart';
import '../../../domain/usecases/watch_bookmark_status_usecase.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/services/share_service.dart';

class MovieDetailsViewModel extends BaseViewModel {
  final _getMovieDetailsUseCase = locator<GetMovieDetailsUseCase>();
  final _bookmarkMovieUseCase = locator<BookmarkMovieUseCase>();
  final _removeBookmarkUseCase = locator<RemoveBookmarkUseCase>();
  final _checkBookmarkStatusUseCase = locator<CheckBookmarkStatusUseCase>();
  final _watchBookmarkStatusUseCase = locator<WatchBookmarkStatusUseCase>();
  final _snackbarService = locator<SnackbarService>();
  final _shareService = locator<ShareService>();

  MovieDetails? _movieDetails;
  bool _isBookmarked = false;
  String? _errorMessage;
  StreamSubscription<bool>? _bookmarkStatusSubscription;

  MovieDetails? get movieDetails => _movieDetails;
  bool get isBookmarked => _isBookmarked;
  String? get errorMessage => _errorMessage;
  bool get hasMovieDetails => _movieDetails != null;
  @override
  bool get hasError => _errorMessage != null;

  Future<void> initialize(int movieId) async {
    await loadMovieDetails(movieId);
    await _setupBookmarkStatusStream(movieId);
  }

  Future<void> loadMovieDetails(int movieId) async {
    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      _movieDetails = await _getMovieDetailsUseCase.execute(movieId);
      _isBookmarked = await _checkBookmarkStatusUseCase.execute(movieId);
      notifyListeners();
    } catch (error) {
      _errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  Future<void> _setupBookmarkStatusStream(int movieId) async {
    try {
      // Cancel any existing subscription
      await _bookmarkStatusSubscription?.cancel();
      
      // Set up reactive stream for bookmark status
      _bookmarkStatusSubscription = _watchBookmarkStatusUseCase.execute(movieId).listen(
        (isBookmarked) {
          _isBookmarked = isBookmarked;
          // Update the movie details with new bookmark status
          if (_movieDetails != null) {
            _movieDetails = _movieDetails!.copyWith(isBookmarked: isBookmarked);
          }
          LoggerService.info('Bookmark status updated to: $isBookmarked', tag: 'MovieDetailsViewModel');
          notifyListeners();
        },
        onError: (error) {
          LoggerService.error('Error in bookmark status stream', tag: 'MovieDetailsViewModel', error: error);
        },
      );
      
      LoggerService.info('Bookmark status stream setup successfully', tag: 'MovieDetailsViewModel');
    } catch (error) {
      LoggerService.error('Error setting up bookmark status stream', tag: 'MovieDetailsViewModel', error: error);
    }
  }

  Future<void> toggleBookmark() async {
    if (_movieDetails == null) return;

    setBusyForObject('bookmark', true);
    
    try {
      if (_isBookmarked) {
        await _removeBookmarkUseCase.execute(_movieDetails!.id);
        _snackbarService.showSnackbar(
          message: 'Removed from bookmarks',
          duration: const Duration(seconds: 2),
        );
        LoggerService.info('Successfully removed bookmark for movie: ${_movieDetails!.title}', tag: 'MovieDetailsViewModel');
      } else {
        await _bookmarkMovieUseCase.execute(_movieDetails!);
        _snackbarService.showSnackbar(
          message: 'Added to bookmarks',
          duration: const Duration(seconds: 2),
        );
        LoggerService.info('Successfully added bookmark for movie: ${_movieDetails!.title}', tag: 'MovieDetailsViewModel');
      }
      
      // No need to manually update bookmark status - the stream will handle it automatically
      
    } catch (error) {
      final errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      _snackbarService.showSnackbar(
        message: 'Failed to update bookmark: $errorMessage',
        duration: const Duration(seconds: 3),
      );
      LoggerService.error('Bookmark toggle error', tag: 'MovieDetailsViewModel', error: error);
      setErrorForObject('bookmark', error);
    } finally {
      setBusyForObject('bookmark', false);
    }
  }

  Future<void> shareMovie() async {
    if (_movieDetails == null) return;

    try {
      await _shareService.shareMovie(_movieDetails!.id, _movieDetails!.title);
      LoggerService.info('Successfully shared movie: ${_movieDetails!.title}', tag: 'MovieDetailsViewModel');
    } catch (error) {
      _snackbarService.showSnackbar(
        message: 'Failed to share movie',
        duration: const Duration(seconds: 2),
      );
      LoggerService.error('Share movie error', tag: 'MovieDetailsViewModel', error: error);
    }
  }

  void clearError() {
    _errorMessage = null;
    clearErrors();
    notifyListeners();
  }

  @override
  void dispose() {
    _bookmarkStatusSubscription?.cancel();
    super.dispose();
  }
}