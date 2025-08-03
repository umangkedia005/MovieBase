import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'movie_details_viewmodel.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import '../../../core/theme/app_theme.dart';

class MovieDetailsView extends StackedView<MovieDetailsViewModel> {
  final int movieId;
  
  const MovieDetailsView({Key? key, required this.movieId}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    MovieDetailsViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: _buildBody(context, viewModel),
    );
  }

  Widget _buildBody(BuildContext context, MovieDetailsViewModel viewModel) {
    if (viewModel.isBusy && !viewModel.hasMovieDetails) {
      return _buildLoadingState();
    }

    if (viewModel.hasError && !viewModel.hasMovieDetails) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.primaryColor,
          elevation: 0,
        ),
        body: AppErrorWidget(
          message: viewModel.errorMessage!,
          onRetry: () => viewModel.loadMovieDetails(movieId),
        ),
      );
    }

    if (!viewModel.hasMovieDetails) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.primaryColor,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'Movie not found',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final movie = viewModel.movieDetails!;
    
    return CustomScrollView(
      slivers: [
        // App Bar with backdrop
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppTheme.primaryColor,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (movie.backdropPath != null)
                  CachedNetworkImage(
                    imageUrl: movie.backdropPath!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppTheme.surfaceColor,
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppTheme.surfaceColor,
                      child: const Icon(
                        Icons.movie,
                        color: AppTheme.textSecondary,
                        size: 64,
                      ),
                    ),
                  )
                else
                  Container(
                    color: AppTheme.surfaceColor,
                    child: const Icon(
                      Icons.movie,
                      color: AppTheme.textSecondary,
                      size: 64,
                    ),
                  ),
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppTheme.backgroundColor.withOpacity(0.8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: viewModel.shareMovie,
            ),
            IconButton(
              icon: viewModel.busy('bookmark')
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.accentColor,
                        ),
                      ),
                    )
                  : Icon(
                      viewModel.isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_outline,
                      color: viewModel.isBookmarked
                          ? AppTheme.accentColor
                          : AppTheme.textPrimary,
                    ),
              onPressed: viewModel.toggleBookmark,
            ),
          ],
        ),

        // Movie details content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Movie poster and basic info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Poster
                    Hero(
                      tag: 'movie_poster_${movie.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 120,
                          height: 180,
                          child: movie.posterPath != null
                              ? CachedNetworkImage(
                                  imageUrl: movie.posterPath!,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: AppTheme.surfaceColor,
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: AppTheme.surfaceColor,
                                    child: const Icon(
                                      Icons.movie,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                )
                              : Container(
                                  color: AppTheme.surfaceColor,
                                  child: const Icon(
                                    Icons.movie,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Movie info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Rating and year
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: AppTheme.getRatingColor(movie.voteAverage),
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                AppTheme.formatRating(movie.voteAverage),
                                style: TextStyle(
                                  color: AppTheme.getRatingColor(movie.voteAverage),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (movie.releaseDate != null) ...[
                                const SizedBox(width: 16),
                                Text(
                                  movie.releaseDate!.year.toString(),
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          
                          // Runtime
                          if (movie.runtime != null)
                            Text(
                              movie.formattedRuntime,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          
                          // Genres
                          if (movie.genres.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: movie.genres.take(3).map((genre) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    genre.name,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Overview
                if (movie.overview.isNotEmpty) ...[
                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Additional details
                if (movie.budget != null || movie.revenue != null) ...[
                  const Text(
                    'Box Office',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (movie.budget != null)
                    _buildDetailRow('Budget', movie.formattedBudget),
                  if (movie.revenue != null)
                    _buildDetailRow('Revenue', movie.formattedRevenue),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingShimmer(
                  width: 120,
                  height: 180,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LoadingShimmer(
                        width: double.infinity,
                        height: 24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      LoadingShimmer(
                        width: 120,
                        height: 16,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      LoadingShimmer(
                        width: 80,
                        height: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            LoadingShimmer(
              width: 100,
              height: 18,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            ...List.generate(4, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LoadingShimmer(
                width: double.infinity,
                height: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  MovieDetailsViewModel viewModelBuilder(BuildContext context) => MovieDetailsViewModel();

  @override
  void onViewModelReady(MovieDetailsViewModel viewModel) => viewModel.initialize(movieId);
}