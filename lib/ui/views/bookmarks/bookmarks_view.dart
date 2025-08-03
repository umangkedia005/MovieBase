import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'bookmarks_viewmodel.dart';
import '../../widgets/movie_grid.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import '../../../core/theme/app_theme.dart';
import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';

class BookmarksView extends StackedView<BookmarksViewModel> {
  const BookmarksView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    BookmarksViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          viewModel.hasBookmarks 
              ? 'Bookmarks (${viewModel.bookmarkedMovies.length})'
              : 'Bookmarks',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          if (viewModel.hasBookmarks)
            IconButton(
              icon: const Icon(
                Icons.share,
                color: AppTheme.textPrimary,
              ),
              onPressed: viewModel.shareBookmarks,
            ),
          if (viewModel.hasBookmarks)
            IconButton(
              icon: const Icon(
                Icons.refresh,
                color: AppTheme.textPrimary,
              ),
              onPressed: viewModel.refreshBookmarks,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.refreshBookmarks,
        color: AppTheme.accentColor,
        backgroundColor: AppTheme.surfaceColor,
        child: _buildBody(context, viewModel),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BookmarksViewModel viewModel) {
    // Show loading state
    if (viewModel.isBusy && !viewModel.hasBookmarks) {
      return const MovieGridShimmer(itemCount: 6);
    }

    // Show error state
    if (viewModel.hasError && !viewModel.hasBookmarks) {
      return AppErrorWidget(
        message: viewModel.errorMessage!,
        onRetry: viewModel.refreshBookmarks,
        icon: Icons.error_outline,
      );
    }

    // Show empty state
    if (viewModel.showEmptyState) {
      return const EmptyStateWidget(
        title: 'No Bookmarks Yet',
        message: 'Movies you bookmark will appear here.\nStart exploring and save your favorites!',
        icon: Icons.bookmark_outline,
      );
    }

    // Show bookmarked movies
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          MovieGrid(
            movies: viewModel.bookmarkedMovies,
            onMovieTap: _navigateToMovieDetails,
            showBookmarkIcon: true,
            crossAxisCount: _getCrossAxisCount(context),
            padding: const EdgeInsets.all(16),
          ),
          
          // Show loading indicator when refreshing
          if (viewModel.isBusy && viewModel.hasBookmarks)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
              ),
            ),
        ],
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      return 3; // Tablet
    } else if (screenWidth > 400) {
      return 2; // Large phone
    } else {
      return 2; // Small phone
    }
  }

  void _navigateToMovieDetails(movie) {
    locator<NavigationService>().navigateToMovieDetailsView(movieId: movie.id);
  }

  @override
  BookmarksViewModel viewModelBuilder(BuildContext context) => BookmarksViewModel();

  @override
  void onViewModelReady(BookmarksViewModel viewModel) => viewModel.initialize();
}