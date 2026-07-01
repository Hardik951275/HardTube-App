import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class YouTubeService {
  final Dio _dio = Dio();

  final String baseUrl = "http://127.0.0.1:8000";

  // Trending Videos
  Future<List<dynamic>> getTrendingVideos() async {
    final response = await _dio.get(
      '$baseUrl/api/v1/youtube/trending',
    );

    debugPrint("TRENDING RESPONSE:");
    debugPrint({response.data}.toString());

    final data = response.data;

    if (data is List) {
      return data;
    }

    if (data['videos'] != null) {
      return data['videos'];
    }

    if (data['items'] != null) {
      return data['items'];
    }

    return [];
  }

  // Search Videos
  Future<List<dynamic>> searchVideos(String query) async {
    final response = await _dio.get(
      '$baseUrl/api/v1/youtube/search',
      queryParameters: {
        'q': query,
      },
    );

    debugPrint("SEARCH RESPONSE:");
    debugPrint({response.data}.toString());

    final data = response.data;

    if (data is List) {
      return data;
    }

    if (data['videos'] != null) {
      return data['videos'];
    }

    if (data['items'] != null) {
      return data['items'];
    }

    return [];
  }

  // Video Details
  Future<dynamic> getVideoDetails(String videoId) async {
    final response = await _dio.get(
      '$baseUrl/api/v1/youtube/video/$videoId',
    );

    debugPrint("VIDEO DETAILS RESPONSE:");
    debugPrint({response.data}.toString());

    return response.data;
  }
  Future<List<dynamic>> getRelatedVideos(
    String videoId) async {

  final response = await _dio.get(
    "$baseUrl/api/v1/youtube/related/$videoId",
  );

  return response.data;
}
}

