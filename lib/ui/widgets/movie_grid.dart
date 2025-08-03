import 'package:flutter/material.dart';
import '../../domain/entities/movie.dart';
import 'movie_card.dart';

class MovieGrid extends StatelessWidget {
  final List<Movie> movies;
  final Function(Movie) onMovieTap;
  final bool showBookmarkIcon;
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsets padding;

  const MovieGrid({
    Key? key,
    required this.movies,
    required this.onMovieTap,
    this.showBookmarkIcon = false,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.7,
    this.padding = const EdgeInsets.all(16),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: padding,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return MovieCard(
            movie: movie,
            onTap: () => onMovieTap(movie),
            showBookmarkIcon: showBookmarkIcon,
          );
        },
      ),
    );
  }
}

class MovieHorizontalList extends StatelessWidget {
  final List<Movie> movies;
  final Function(Movie) onMovieTap;
  final bool showBookmarkIcon;
  final double height;
  final EdgeInsets padding;

  const MovieHorizontalList({
    Key? key,
    required this.movies,
    required this.onMovieTap,
    this.showBookmarkIcon = false,
    this.height = 220,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: height,
      child: ListView.builder(
        padding: padding,
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return MovieCard(
            movie: movie,
            onTap: () => onMovieTap(movie),
            showBookmarkIcon: showBookmarkIcon,
            width: 150,
            height: height,
          );
        },
      ),
    );
  }
}