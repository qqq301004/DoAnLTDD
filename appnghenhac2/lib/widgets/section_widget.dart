import 'package:flutter/material.dart';
import '../models/track.dart';
import '../screens/player_screen.dart';

class SectionWidget extends StatelessWidget {
  final String title;
  final List<Track> tracks;

  const SectionWidget({
    super.key,
    required this.title,
    required this.tracks,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                child: const Text("Hiện tất cả",
                    style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: tracks.length,
            itemBuilder: (context, index) {
              final track = tracks[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PlayerScreen(track: track)),
                  );
                },
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Builder(builder: (ctx) {
                          final art = track.artwork;
                          if (art != null && art.isNotEmpty) {
                            if (art.startsWith('http') || art.startsWith('https')) {
                              return Image.network(
                                art,
                                fit: BoxFit.cover,
                                height: 140,
                                width: 140,
                                errorBuilder: (c, e, s) => Container(
                                  height: 140,
                                  width: 140,
                                  color: Colors.deepPurple.shade400,
                                  child: const Icon(Icons.music_note, color: Colors.white, size: 36),
                                ),
                              );
                            } else if (art.startsWith('assets/')) {
                              return Image.asset(art, fit: BoxFit.cover, height: 140, width: 140);
                            }
                          }
                          return Container(
                            height: 140,
                            width: 140,
                            color: Colors.deepPurple.shade400,
                            child: const Icon(Icons.music_note, color: Colors.white, size: 36),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        track.title,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        track.artist,
                        style: const TextStyle(color: Colors.white70),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
