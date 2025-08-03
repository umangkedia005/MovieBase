import 'dart:async';
import 'package:movie_base/app/app.router.dart';
import 'package:stacked/stacked.dart';
import 'package:uni_links/uni_links.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../ui/views/movie_details/movie_details_view.dart';
import '../../ui/views/search/search_view.dart';
import '../../ui/views/bookmarks/bookmarks_view.dart';


class DeepLinkService with ListenableServiceMixin {
  final NavigationService _navigationService;
  
  // Observable for deep link state
  final ReactiveValue<String?> _currentLink = ReactiveValue<String?>(null);
  String? get currentLink => _currentLink.value;
  
  // Store pending initial link
  String? _pendingInitialLink;

  DeepLinkService(this._navigationService) {
    listenToReactiveValues([_currentLink]);
  }

  /// Initialize deep linking
  Future<void> initialize() async {
    try {
      print('DeepLinkService: Initializing deep linking...');
      
      // Handle initial link if app was opened from a link
      final initialLink = await getInitialLink();
      print('DeepLinkService: Initial link: $initialLink');
      
      if (initialLink != null) {
        // Store the initial link to process after app is settled
        _pendingInitialLink = initialLink;
      }

      // Listen for incoming links when app is already running
      uriLinkStream.listen((Uri? uri) {
        if (uri != null) {
          print('DeepLinkService: Received URI link: $uri');
          _handleLink(uri.toString());
        }
      }, onError: (err) {
        print('Deep link error: $err');
      });
      
      print('DeepLinkService: Deep linking initialized successfully');
    } catch (e) {
      print('Failed to initialize deep linking: $e');
    }
  }

  /// Process pending initial link after app is settled
  void processPendingLink() {
    if (_pendingInitialLink != null) {
      print('DeepLinkService: Processing pending initial link: $_pendingInitialLink');
      // Add additional delay to ensure navigation is ready
      Future.delayed(const Duration(milliseconds: 500), () {
        _handleLink(_pendingInitialLink!);
        _pendingInitialLink = null;
      });
    }
  }

  /// Handle incoming deep links
  void _handleLink(String link) {
    print('DeepLinkService: Handling link: $link');
    _currentLink.value = link;
    
    try {
      final uri = Uri.parse(link);
      print('DeepLinkService: Parsed URI - host: ${uri.host}, query: ${uri.queryParameters}');
      
      switch (uri.host) {
        case 'movie':
          print('DeepLinkService: Processing movie link');
          _handleMovieLink(uri);
          break;
        case 'search':
          print('DeepLinkService: Processing search link');
          _handleSearchLink(uri);
          break;
        case 'bookmarks':
          print('DeepLinkService: Processing bookmarks link');
          _handleBookmarksLink(uri);
          break;
        default:
          print('Unknown deep link host: ${uri.host}');
      }
    } catch (e) {
      print('Error parsing deep link: $e');
    }
  }

         /// Handle movie detail deep links
  void _handleMovieLink(Uri uri) {
    final movieId = uri.queryParameters['id'];
    print('DeepLinkService: Movie ID from URI: $movieId');
    
    if (movieId != null) {
      final id = int.tryParse(movieId);
      print('DeepLinkService: Parsed movie ID: $id');
      
      if (id != null) {
        // Use a more reliable navigation approach
        _navigateToMovieDetails(id);
      } else {
        print('DeepLinkService: Failed to parse movie ID: $movieId');
      }
    } else {
      print('DeepLinkService: No movie ID found in URI');
    }
  }

  /// Navigate to movie details with retry logic
  void _navigateToMovieDetails(int movieId) {
    print('DeepLinkService: Attempting navigation to MovieDetailsView with ID: $movieId');
    
    // Add delay before navigation to ensure everything is ready
    Future.delayed(const Duration(milliseconds: 300), () {
      // Try multiple navigation approaches
      try {
        // First try: Use navigation service method
        _navigationService.navigateToMovieDetailsView(movieId: movieId);
        print('DeepLinkService: Navigation successful using navigateToMovieDetailsView');
      } catch (e) {
        print('DeepLinkService: First navigation attempt failed: $e');
        
        try {
          // Second try: Use direct view navigation
          _navigationService.navigateToView(MovieDetailsView(movieId: movieId));
          print('DeepLinkService: Navigation successful using navigateToView');
        } catch (e2) {
          print('DeepLinkService: Second navigation attempt failed: $e2');
          
          // Third try: Use replace with method
          try {
            _navigationService.replaceWithMovieDetailsView(movieId: movieId);
            print('DeepLinkService: Navigation successful using replaceWithMovieDetailsView');
          } catch (e3) {
            print('DeepLinkService: All navigation attempts failed: $e3');
          }
        }
      }
    });
  }

  /// Handle search deep links
  void _handleSearchLink(Uri uri) {
    final query = uri.queryParameters['q'];
    print('DeepLinkService: Search query from URI: $query');
    _navigateToSearch();
  }

  /// Navigate to search with retry logic
  void _navigateToSearch() {
    print('DeepLinkService: Attempting navigation to SearchView');
    
    // Add delay before navigation to ensure everything is ready
    Future.delayed(const Duration(milliseconds: 300), () {
      try {
        // First try: Use navigation service method
        _navigationService.navigateToSearchView();
        print('DeepLinkService: Navigation successful using navigateToSearchView');
      } catch (e) {
        print('DeepLinkService: First search navigation attempt failed: $e');
        
        try {
          // Second try: Use direct view navigation
          _navigationService.navigateToView(const SearchView());
          print('DeepLinkService: Search navigation successful using navigateToView');
        } catch (e2) {
          print('DeepLinkService: Second search navigation attempt failed: $e2');
          
          // Third try: Use replace with method
          try {
            _navigationService.replaceWithSearchView();
            print('DeepLinkService: Search navigation successful using replaceWithSearchView');
          } catch (e3) {
            print('DeepLinkService: All search navigation attempts failed: $e3');
          }
        }
      }
    });
  }

  /// Handle bookmarks deep links
  void _handleBookmarksLink(Uri uri) {
    _navigateToBookmarks();
  }

  /// Navigate to bookmarks with retry logic
  void _navigateToBookmarks() {
    print('DeepLinkService: Attempting navigation to BookmarksView');
    
    // Add delay before navigation to ensure everything is ready
    Future.delayed(const Duration(milliseconds: 300), () {
      try {
        // First try: Use navigation service method
        _navigationService.navigateToBookmarksView();
        print('DeepLinkService: Navigation successful using navigateToBookmarksView');
      } catch (e) {
        print('DeepLinkService: First bookmarks navigation attempt failed: $e');
        
        try {
          // Second try: Use direct view navigation
          _navigationService.navigateToView(const BookmarksView());
          print('DeepLinkService: Bookmarks navigation successful using navigateToView');
        } catch (e2) {
          print('DeepLinkService: Second bookmarks navigation attempt failed: $e2');
          
          // Third try: Use replace with method
          try {
            _navigationService.replaceWithBookmarksView();
            print('DeepLinkService: Bookmarks navigation successful using replaceWithBookmarksView');
          } catch (e3) {
            print('DeepLinkService: All bookmarks navigation attempts failed: $e3');
          }
        }
      }
    });
  }

  /// Generate deep link for movie details
  String generateMovieLink(int movieId) {
    return 'moviebase://movie?id=$movieId';
  }

  /// Generate deep link for search
  String generateSearchLink([String? query]) {
    if (query != null) {
      return 'moviebase://search?q=${Uri.encodeComponent(query)}';
    }
    return 'moviebase://search';
  }

  /// Generate deep link for bookmarks
  String generateBookmarksLink() {
    return 'moviebase://bookmarks';
  }
} 