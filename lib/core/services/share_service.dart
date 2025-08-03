import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';
import 'package:share_plus/share_plus.dart';
import 'deep_link_service.dart';

class ShareService with ListenableServiceMixin {
  final DeepLinkService _deepLinkService;
  
  ShareService(this._deepLinkService);

  /// Share a movie with deep link
  Future<void> shareMovie(int movieId, String movieTitle) async {
    final deepLink = _deepLinkService.generateMovieLink(movieId);
    final shareText = 'Check out "$movieTitle" on MovieBase!\n\n$deepLink';
    
    await Share.share(shareText, subject: 'MovieBase - $movieTitle');
  }

  /// Share search results
  Future<void> shareSearch(String query) async {
    final deepLink = _deepLinkService.generateSearchLink(query);
    final shareText = 'Search for "$query" on MovieBase!\n\n$deepLink';
    
    await Share.share(shareText, subject: 'MovieBase - Search: $query');
  }

  /// Share bookmarks
  Future<void> shareBookmarks() async {
    final deepLink = _deepLinkService.generateBookmarksLink();
    final shareText = 'Check out my bookmarked movies on MovieBase!\n\n$deepLink';
    
    await Share.share(shareText, subject: 'MovieBase - My Bookmarks');
  }
} 