import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/video_provider.dart';
import 'video_player_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VideoProvider>(context);

    final historyVideos = provider.historyVideos;

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,

        title: const Text(
          "Watch History",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          // CLEAR HISTORY BUTTON
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {

              provider.historyVideos.clear();

              provider.notifyListeners();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("History Cleared"),
                ),
              );
            },
          ),
        ],
      ),

      body: historyVideos.isEmpty
          ? const Center(
              child: Text(
                "No history found",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            )

          : ListView.builder(
              itemCount: historyVideos.length,

              itemBuilder: (context, index) {

                final video = historyVideos[index];

                final videoId =
                    video['videoId'] ?? '';

                final title =
                    video['title'] ?? 'No Title';

                final thumbnail =
                    video['thumbnail'] ?? '';

                return InkWell(
                  onTap: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPlayerScreen(
                          videoId: videoId,
                          title: title,
                          thumbnail: thumbnail,
                        ),
                      ),
                    );
                  },

                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius:
                          BorderRadius.circular(14),
                    ),

                    child: Row(
                      children: [

                        // THUMBNAIL
                        ClipRRect(
                          borderRadius:
                              const BorderRadius.horizontal(
                            left: Radius.circular(14),
                          ),

                          child: Image.network(
                            thumbnail,
                            width: 140,
                            height: 90,
                            fit: BoxFit.cover,

                            errorBuilder:
                                (
                                  context,
                                  error,
                                  stackTrace,
                                ) {
                              return Container(
                                width: 140,
                                height: 90,
                                color: Colors.black26,
                                child: const Icon(
                                  Icons.image,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                        ),

                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.all(12),

                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                // TITLE
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow:
                                      TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  "Watched on HardTube",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // DELETE SINGLE VIDEO
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),

                          onPressed: () {

                            provider.historyVideos
                                .removeAt(index);

                            provider.notifyListeners();

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Removed from history",
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}