import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/video_provider.dart';
import 'video_player_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      Provider.of<VideoProvider>(
        context,
        listen: false,
      ).fetchTrendingVideos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VideoProvider>(context);

    final videos = _searchController.text.isEmpty
        ? provider.trendingVideos
        : provider.searchResults;

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,

        title: const Row(
          children: [
            Icon(
              Icons.play_circle_fill,
              color: Colors.red,
              size: 32,
            ),
            SizedBox(width: 8),
            Text(
              "HardTube",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),

        actions: [

          // HISTORY BUTTON
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),

          // LOGIN BUTTON
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
          ),
        ],
      ),

      drawer: Drawer(
        backgroundColor: Colors.black,
        child: ListView(
          children: [

            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.red,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 60,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "HardTube",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(
                Icons.home,
                color: Colors.white,
              ),
              title: const Text(
                "Home",
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.history,
                color: Colors.white,
              ),
              title: const Text(
                "History",
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HistoryScreen(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.login,
                color: Colors.white,
              ),
              title: const Text(
                "Login",
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),

              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.shade900,

                hintText: "Search videos...",
                hintStyle: const TextStyle(
                  color: Colors.white70,
                ),

                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.white,
                ),

                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Colors.red,
                  ),
                  onPressed: () async {

                    if (_searchController.text.trim().isEmpty) {
                      provider.fetchTrendingVideos();
                    } else {
                      await provider.searchVideos(
                        _searchController.text,
                      );
                    }

                    setState(() {});
                  },
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),

              onSubmitted: (value) async {

                if (value.trim().isEmpty) {
                  provider.fetchTrendingVideos();
                } else {
                  await provider.searchVideos(value);
                }

                setState(() {});
              },
            ),
          ),

          // LOADING
          if (provider.isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.red,
                ),
              ),
            )

          // NO VIDEOS
          else if (videos.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  "No videos found",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            )

          // VIDEO LIST
          else
            Expanded(
              child: RefreshIndicator(                    
                onRefresh: () async {
                  await provider.fetchTrendingVideos();
                },

                child: ListView.builder(
                  itemCount: videos.length,

                  itemBuilder: (context, index) {

                    final video = videos[index];

                    print(video);

                    // VIDEO ID
                    final videoId =
                        video['id'] is Map
                            ? video['id']['videoId'] ?? ''
                            : video['id'] ?? '';

                    // SNIPPET
                    final snippet =
                        video['snippet'] ?? {};

                    // TITLE
                    final title =
                        snippet['title'] ??
                        video['title'] ??
                        'No Title';

                    // CHANNEL
                    final channel =
                        snippet['channelTitle'] ??
                        'Unknown Channel';

                    // THUMBNAIL
                    final thumbnail =
                        snippet['thumbnails']?['high']?['url'] ??
                        snippet['thumbnails']?['medium']?['url'] ??
                        snippet['thumbnails']?['default']?['url'] ??
                        '';

                    // SKIP EMPTY VIDEO
                    if (videoId.isEmpty) {
                      return const SizedBox();
                    }

                    return InkWell(
                      onTap: () {

                        provider.saveToHistory(
                          videoId,
                          title,
                          thumbnail,
                        );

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

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [

                            // THUMBNAIL
                            ClipRRect(
                              borderRadius:
                                  const BorderRadius.vertical(
                                top: Radius.circular(14),
                              ),

                              child: Image.network(
                                thumbnail,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,

                                errorBuilder:
                                    (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                  return Container(
                                    height: 220,
                                    color: Colors.black26,
                                    child: const Center(
                                      child: Icon(
                                        Icons.image,
                                        color: Colors.white,
                                        size: 50,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            Padding(
                              padding:
                                  const EdgeInsets.all(12),

                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [

                                  // CHANNEL AVATAR
                                  CircleAvatar(
                                    backgroundColor:
                                        Colors.red,
                                    child: Text(
                                      channel.isNotEmpty
                                          ? channel[0]
                                              .toUpperCase()
                                          : "H",
                                      style:
                                          const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  // TITLE + CHANNEL
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [

                                        Text(
                                          title,
                                          maxLines: 2,
                                          overflow:
                                              TextOverflow
                                                  .ellipsis,

                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.white,
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight
                                                    .bold,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 6,
                                        ),

                                        Text(
                                          channel,
                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // MORE BUTTON
                                  IconButton(
                                    icon: const Icon(
                                      Icons.more_vert,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}