import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../providers/video_provider.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  final String title;
  final String thumbnail;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    required this.title,
    required this.thumbnail,
  });

  @override
  State<VideoPlayerScreen> createState() =>
      _VideoPlayerScreenState();
}

class _VideoPlayerScreenState
    extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();

    _controller = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );

    _controller.loadVideoById(
      videoId: widget.videoId,
    );

    Future.microtask(() async {
      final provider =
          Provider.of<VideoProvider>(
        context,
        listen: false,
      );

      await provider.saveToHistory(
        widget.videoId,
        widget.title,
        widget.thumbnail,
      );

      await provider.fetchRelatedVideos(
        widget.videoId,
      );
    });

    _controller.listen((event) {
      if (event.playerState ==
          PlayerState.ended) {
        _playNextVideo();
      }
    });
  }

  void _playNextVideo() {
    final provider =
        Provider.of<VideoProvider>(
      context,
      listen: false,
    );

    if (provider.relatedVideos.isEmpty) {
      return;
    }

    final nextVideo =
        provider.relatedVideos.first;

    final nextVideoId =
        nextVideo['id'] is Map
            ? nextVideo['id']['videoId']
            : nextVideo['id'];

    final snippet =
        nextVideo['snippet'] ?? {};

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoId: nextVideoId,
          title: snippet['title'] ??
              'No Title',
          thumbnail: snippet['thumbnails']
                      ?['high']
                  ?['url'] ??
              '',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<VideoProvider>(
      context,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [

          /// VIDEO PLAYER
          AspectRatio(
            aspectRatio: 16 / 9,
            child: YoutubePlayer(
              controller: _controller,
            ),
          ),

          /// TITLE
          Padding(
            padding:
                const EdgeInsets.all(12),
            child: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          /// PREVIOUS / NEXT
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.skip_previous,
                  color: Colors.white,
                  size: 35,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.skip_next,
                  color: Colors.white,
                  size: 35,
                ),
                onPressed: () {
                  _playNextVideo();
                },
              ),
            ],
          ),

          const Divider(
            color: Colors.white24,
          ),

          const Padding(
            padding:
                EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Align(
              alignment:
                  Alignment.centerLeft,
              child: Text(
                "Related Videos",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// RELATED VIDEOS
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : ListView.builder(
                    itemCount: provider
                        .relatedVideos
                        .length,
                    itemBuilder:
                        (context, index) {
                      final video = provider
                              .relatedVideos[
                          index];

                      final videoId =
                          video['id']
                                  is Map
                              ? video['id']
                                      [
                                      'videoId'] ??
                                  ''
                              : video['id'] ??
                                  '';

                      if (videoId.isEmpty) {
                        return const SizedBox();
                      }

                      final snippet =
                          video['snippet'] ??
                              {};

                      final title =
                          snippet['title'] ??
                              'No Title';

                      final channel =
                          snippet[
                                  'channelTitle'] ??
                              '';

                      final thumbnail =
                          snippet['thumbnails']
                                      ?['high']
                                  ?['url'] ??
                              snippet['thumbnails']
                                      ?[
                                      'medium']
                                  ?['url'] ??
                              '';

                      return ListTile(
                        leading: Image.network(
                          thumbnail,
                          width: 120,
                          fit: BoxFit.cover,
                        ),
                        title: Text(
                          title,
                          maxLines: 2,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            color:
                                Colors.white,
                          ),
                        ),
                        subtitle: Text(
                          channel,
                          style:
                              const TextStyle(
                            color:
                                Colors.white70,
                          ),
                        ),
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  VideoPlayerScreen(
                                videoId:
                                    videoId,
                                title:
                                    title,
                                thumbnail:
                                    thumbnail,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}