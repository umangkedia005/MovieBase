import 'dart:async';
import 'package:stacked/stacked.dart';
import '../../../app/app.locator.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/usecases/search_movies_usecase.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/services/share_service.dart';
import '../../../core/services/logger_service.dart';

class SearchViewModel extends BaseViewModel {
  final _searchMoviesUseCase = locator<SearchMoviesUseCase>();
  final _shareService = locator<ShareService>();

  List<Movie> _searchResults = [];
  String _searchQuery = '';
  Timer? _debounceTimer;
  String? _errorMessage;

  List<Movie> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;
  bool get hasResults => _searchResults.isNotEmpty;
  bool get hasQuery => _searchQuery.isNotEmpty;
  bool get hasError => _errorMessage != null;
  bool get showEmptyState => !isBusy && hasQuery && !hasResults && !hasError;

  void updateSearchQuery(String query) {
    _searchQuery = query.trim();
    _errorMessage = null;
    notifyListeners();

    // Cancel previous timer
    _debounceTimer?.cancel();

    if (_searchQuery.isEmpty) {
      _searchResults.clear();
      notifyListeners();
      return;
    }

    // Set up debounced search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchQuery);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _searchMoviesUseCase.execute(query);
      notifyListeners();
    } catch (error) {
      _errorMessage = ErrorHandler.getUserFriendlyMessage(
        ErrorHandler.handleError(error),
      );
      _searchResults.clear();
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  Future<void> retrySearch() async {
    if (_searchQuery.isNotEmpty) {
      await _performSearch(_searchQuery);
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults.clear();
    _errorMessage = null;
    _debounceTimer?.cancel();
    clearErrors();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    clearErrors();
    notifyListeners();
  }

  Future<void> shareSearch() async {
    if (_searchQuery.isEmpty) return;

    try {
      await _shareService.shareSearch(_searchQuery);
      LoggerService.info('Successfully shared search: $_searchQuery', tag: 'SearchViewModel');
    } catch (error) {
      LoggerService.error('Share search error', tag: 'SearchViewModel', error: error);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}