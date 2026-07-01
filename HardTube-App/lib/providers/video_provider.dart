import 'package:flutter/material.dart';
import '../services/youtube_service.dart';

class VideoProvider extends ChangeNotifier {
  final YouTubeService _youtubeService = YouTubeService();

  List<dynamic> trendingVideos = [];
  List<dynamic> searchResults = [];
  List<dynamic> historyVideos = [];
  List<dynamic> relatedVideos = [];

  bool isLoading = false;

  // Trending Videos
  Future<void> fetchTrendingVideos() async {
    try {
      isLoading = true;
      notifyListeners();

      final data = await _youtubeService.getTrendingVideos();

      trendingVideos = data;

      debugPrint("TRENDING VIDEOS:");

      debugPrint({trendingVideos}.toString());
    } catch (e) {
      debugPrint("Trending Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Search Videos
  Future<void> searchVideos(String query) async {
    try {
      isLoading = true;
      notifyListeners();

      final data = await _youtubeService.searchVideos(query);

      searchResults = data;

      debugPrint("SEARCH RESULTS:");
      debugPrint({searchResults}.toString());
    } catch (e) {
      debugPrint("Search Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

 

  Future<void> fetchRelatedVideos(
    String videoId,
  ) async {
    try {
      isLoading = true;
      notifyListeners();

      relatedVideos =
          await _youtubeService.getRelatedVideos(
        videoId,
      );

    } catch (e) {
      print("Related Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Save To History
  Future<void> saveToHistory(
    String videoId,
    String title,
    String thumbnail,
  ) async {
    historyVideos.add({
      'videoId': videoId,
      'title': title,
      'thumbnail': thumbnail,
    });

    notifyListeners();
  }
}
