import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../models/track.dart';
import 'player_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = Provider.of<AudioPlayerService>(context);
    final favs = player.favoritesList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài hát yêu thích 💖'),
        backgroundColor: Colors.black,
        actions: favs.isNotEmpty
            ? [
                IconButton(
                  tooltip: 'Phát tất cả',
                  icon: const Icon(Icons.play_circle_fill, color: Colors.purpleAccent),
                  onPressed: () {
                    player.setPlaylist(favs, startIndex: 0);
                    if (favs.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PlayerScreen(track: favs[0])),
                      );
                    }
                  },
                ),
              ]
            : null,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2C), Color(0xFF111118)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: favs.isEmpty
            ? const _EmptyFavorites()
            : ListView.builder(
                itemCount: favs.length,
                itemBuilder: (context, index) {
                  final t = favs[index];
                  return _FavoriteTile(track: t, index: index, player: player);
                },
              ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border, size: 96, color: Colors.white30),
            const SizedBox(height: 20),
            const Text(
              'Bạn chưa có bài hát yêu thích nào 😢',
              style: TextStyle(fontSize: 18, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                // ignore: deprecated_member_use
                backgroundColor: Colors.purpleAccent.withOpacity(0.9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              icon: const Icon(Icons.library_music, color: Colors.white),
              label: const Text('Quay lại thư viện', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Track track;
  final int index;
  final AudioPlayerService player;

  const _FavoriteTile({
    required this.track,
    required this.index,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: track.artwork != null
            ? Image.network(
                track.artwork!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, st) => Container(
                  width: 60,
                  height: 60,
                  // ignore: deprecated_member_use
                  color: Colors.purpleAccent.withOpacity(0.16),
                  child: const Icon(Icons.music_note, color: Colors.white),
                ),
              )
            : Container(
                width: 60,
                height: 60,
                // ignore: deprecated_member_use
                color: Colors.purpleAccent.withOpacity(0.16),
                child: const Icon(Icons.music_note, color: Colors.white),
              ),
      ),
      title: Text(
        track.title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        track.artist,
        style: const TextStyle(color: Colors.white60, fontSize: 13),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded,
                color: Colors.purpleAccent, size: 28),
            onPressed: () {
              player.setPlaylist(player.favoritesList, startIndex: index);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PlayerScreen(track: track)),
              );
            },
          ),
          IconButton(
            icon: Icon(
              player.isFavorite(track)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.redAccent,
            ),
            onPressed: () => player.toggleFavorite(track),
          ),
        ],
      ),
      onTap: () {
        player.setPlaylist(player.favoritesList, startIndex: index);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlayerScreen(track: track)),
        );
      },
    );
  }
}
