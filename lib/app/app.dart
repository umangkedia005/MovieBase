import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
import '../app/app.locator.dart';

// Views
import '../ui/views/startup/startup_view.dart';
import '../ui/views/main/main_view.dart';
import '../ui/views/home/home_view.dart';
import '../ui/views/search/search_view.dart';
import '../ui/views/bookmarks/bookmarks_view.dart';
import '../ui/views/movie_details/movie_details_view.dart';

// Services and Repositories
import '../data/network/tmdb_api_service.dart';
import '../data/network/api_client.dart';
import '../data/database/isar_service.dart';
import '../data/datasources/remote_data_source.dart';
import '../data/datasources/local_data_source.dart';
import '../data/repositories/movie_repository_impl.dart';
import '../domain/repositories/movie_repository.dart';
import '../core/services/deep_link_service.dart';
import '../core/services/share_service.dart';

// Use Cases
import '../domain/usecases/get_trending_movies_usecase.dart';
import '../domain/usecases/get_now_playing_movies_usecase.dart';
import '../domain/usecases/get_movie_details_usecase.dart';
import '../domain/usecases/search_movies_usecase.dart';
import '../domain/usecases/bookmark_movie_usecase.dart';
import '../domain/usecases/remove_bookmark_usecase.dart';
import '../domain/usecases/get_bookmarked_movies_usecase.dart';
import '../domain/usecases/check_bookmark_status_usecase.dart';
import '../domain/usecases/watch_bookmarked_movies_usecase.dart';
import '../domain/usecases/watch_bookmark_status_usecase.dart';

@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: MainView),
    MaterialRoute(page: HomeView),
    MaterialRoute(page: SearchView),
    MaterialRoute(page: BookmarksView),
    MaterialRoute(page: MovieDetailsView),
  ],
  dependencies: [
    // Core Services
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: SnackbarService),
    LazySingleton(classType: DeepLinkService),
    LazySingleton(classType: ShareService),
  ],
)
class App {}

// Manual dependency injection setup
Future<void> setupDependencies() async {
  // Database
  final isarService = IsarService.instance;
  
  // Network
  final dio = ApiClient.createDio();
  final apiService = TmdbApiService(dio);
  
  // Data Sources
  final remoteDataSource = RemoteDataSource(apiService);
  final localDataSource = LocalDataSource(isarService);
  
  // Repository
  final movieRepository = MovieRepositoryImpl(remoteDataSource, localDataSource);
  
  // Register manually
  locator.registerLazySingleton<IsarService>(() => isarService);
  locator.registerLazySingleton<TmdbApiService>(() => apiService);
  locator.registerLazySingleton<RemoteDataSource>(() => remoteDataSource);
  locator.registerLazySingleton<LocalDataSource>(() => localDataSource);
  locator.registerLazySingleton<MovieRepository>(() => movieRepository);
  
  // Deep Link Service
  final deepLinkService = DeepLinkService(locator<NavigationService>());
  locator.registerLazySingleton<DeepLinkService>(() => deepLinkService);
  
  // Share Service
  final shareService = ShareService(deepLinkService);
  locator.registerLazySingleton<ShareService>(() => shareService);
  
  // Use Cases
  locator.registerLazySingleton<GetTrendingMoviesUseCase>(() => GetTrendingMoviesUseCase(movieRepository));
  locator.registerLazySingleton<GetNowPlayingMoviesUseCase>(() => GetNowPlayingMoviesUseCase(movieRepository));
  locator.registerLazySingleton<GetMovieDetailsUseCase>(() => GetMovieDetailsUseCase(movieRepository));
  locator.registerLazySingleton<SearchMoviesUseCase>(() => SearchMoviesUseCase(movieRepository));
  locator.registerLazySingleton<BookmarkMovieUseCase>(() => BookmarkMovieUseCase(movieRepository));
  locator.registerLazySingleton<RemoveBookmarkUseCase>(() => RemoveBookmarkUseCase(movieRepository));
  locator.registerLazySingleton<GetBookmarkedMoviesUseCase>(() => GetBookmarkedMoviesUseCase(movieRepository));
  locator.registerLazySingleton<CheckBookmarkStatusUseCase>(() => CheckBookmarkStatusUseCase(movieRepository));
  locator.registerLazySingleton<WatchBookmarkedMoviesUseCase>(() => WatchBookmarkedMoviesUseCase(movieRepository));
  locator.registerLazySingleton<WatchBookmarkStatusUseCase>(() => WatchBookmarkStatusUseCase(movieRepository));
}

