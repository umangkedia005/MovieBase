import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'home_viewmodel.dart';
import '../../widgets/movie_grid.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/movie.dart';
import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    HomeViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'MovieBase',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh,
              color: AppTheme.textPrimary,
            ),
            onPressed: viewModel.refreshMovies,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.refreshMovies,
        color: AppTheme.accentColor,
        backgroundColor: AppTheme.surfaceColor,
        child: _buildBody(context, viewModel),
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeViewModel viewModel) {
    if (viewModel.isBusy && !viewModel.hasTrendingMovies && !viewModel.hasNowPlayingMovies) {
      return _buildLoadingState();
    }

    if (viewModel.hasError && !viewModel.hasTrendingMovies && !viewModel.hasNowPlayingMovies) {
      return AppErrorWidget(
        message: viewModel.errorMessage!,
        onRetry: viewModel.refreshMovies,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Trending Movies Section
          _buildSection(
            context,
            title: 'Trending Movies',
            movies: viewModel.trendingMovies,
            isLoading: viewModel.isBusy && !viewModel.hasTrendingMovies,
            onMovieTap: _navigateToMovieDetails,
          ),

          const SizedBox(height: 24),

          // Now Playing Movies Section
          _buildSection(
            context,
            title: 'Now Playing',
            movies: viewModel.nowPlayingMovies,
            isLoading: viewModel.isBusy && !viewModel.hasNowPlayingMovies,
            onMovieTap: _navigateToMovieDetails,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Trending Movies'),
          const MovieHorizontalListShimmer(),
          const SizedBox(height: 24),
          _buildSectionHeader('Now Playing'),
          const MovieHorizontalListShimmer(),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Movie> movies,
    required bool isLoading,
    required Function(Movie) onMovieTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        const SizedBox(height: 12),
        if (isLoading)
          const MovieHorizontalListShimmer()
        else if (movies.isNotEmpty)
          MovieHorizontalList(
            movies: movies,
            onMovieTap: onMovieTap,
            showBookmarkIcon: true,
          )
        else
          Container(
            height: 220,
            alignment: Alignment.center,
            child: const Text(
              'No movies available',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _navigateToMovieDetails(movie) {
    locator<NavigationService>().navigateToMovieDetailsView(movieId: movie.id);
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  void onViewModelReady(HomeViewModel viewModel) => viewModel.initialize();
}