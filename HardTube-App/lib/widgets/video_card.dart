import 'package:flutter/material.dart';

class VideoCard extends StatelessWidget {
  final String title;
  final String channelTitle;
  final String thumbnailUrl;
  final String videoId;
  final VoidCallback onTap;

  const VideoCard({
    super.key,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
    required this.videoId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          thumbnailUrl,
          width: 140,
          height: 90,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 140,
            height: 90,
            color: Colors.grey[800],
            child: const Icon(Icons.play_circle, size: 40),
          ),
        ),
      ),
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        channelTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}