import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'search_viewmodel.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/movie_grid.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import '../../../core/theme/app_theme.dart';
import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';

class SearchView extends StackedView<SearchViewModel> {
  const SearchView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    SearchViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Search Movies',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          if (viewModel.hasQuery)
            IconButton(
              icon: const Icon(
                Icons.share,
                color: AppTheme.textPrimary,
              ),
              onPressed: viewModel.shareSearch,
            ),
          if (viewModel.hasQuery)
            IconButton(
              icon: const Icon(
                Icons.clear,
                color: AppTheme.textPrimary,
              ),
              onPressed: viewModel.clearSearch,
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          AppSearchBar(
            hintText: 'Search for movies...',
            onChanged: viewModel.updateSearchQuery,
            autofocus: false,
          ),
          
          // Search Results
          Expanded(
            child: _buildSearchResults(context, viewModel),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchViewModel viewModel) {
    // Show initial state
    if (!viewModel.hasQuery && !viewModel.isBusy) {
      return const EmptyStateWidget(
        title: 'Search for Movies',
        message: 'Enter a movie title to start searching',
        icon: Icons.search,
      );
    }

    // Show loading state
    if (viewModel.isBusy) {
      return const MovieGridShimmer(itemCount: 6);
    }

    // Show error state
    if (viewModel.hasError) {
      return AppErrorWidget(
        message: viewModel.errorMessage!,
        onRetry: viewModel.retrySearch,
        icon: Icons.error_outline,
      );
    }

    // Show empty results
    if (viewModel.showEmptyState) {
      return EmptyStateWidget(
        title: 'No Results Found',
        message: 'No movies found for "${viewModel.searchQuery}"\nTry searching with different keywords',
        icon: Icons.movie_outlined,
        onAction: viewModel.clearSearch,
        actionText: 'Clear Search',
      );
    }

    // Show search results
    if (viewModel.hasResults) {
      return SingleChildScrollView(
        child: MovieGrid(
          movies: viewModel.searchResults,
          onMovieTap: _navigateToMovieDetails,
          showBookmarkIcon: true,
          crossAxisCount: _getCrossAxisCount(context),
          padding: const EdgeInsets.all(16),
        ),
      );
    }

    return const SizedBox.shrink();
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
  SearchViewModel viewModelBuilder(BuildContext context) => SearchViewModel();
}