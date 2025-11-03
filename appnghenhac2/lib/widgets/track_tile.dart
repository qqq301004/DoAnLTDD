import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/audio_player_service.dart';
import 'package:provider/provider.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final VoidCallback? onTap;
  final Color? titleColor;
  final Color? subtitleColor;
  final VoidCallback? onMorePressed; // 🔹 Callback cho nút 3 chấm
  final bool showAddToPlaylist;

  const TrackTile({
    super.key,
    required this.track,
    this.onTap,
    this.titleColor,
    this.subtitleColor,
    this.onMorePressed,
    this.showAddToPlaylist = false,
  });

  @override
  Widget build(BuildContext context) {
    final player = Provider.of<AudioPlayerService>(context);
    final isCurrent = player.current?.id == track.id;

    return ListTile(
      leading: CircleAvatar(child: Text(track.title[0])),
      title: Text(track.title, style: TextStyle(color: titleColor)),
      subtitle: Text(track.artist, style: TextStyle(color: subtitleColor)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(player.isFavorite(track) ? Icons.favorite : Icons.favorite_border),
            onPressed: () => player.toggleFavorite(track),
          ),
          // Move "Add to playlist" into the overflow menu so the UI is cleaner.
          IconButton(
            icon: Icon(isCurrent && player.isPlaying ? Icons.pause_circle : Icons.play_circle),
            onPressed: () {
              if (isCurrent) {
                if (player.isPlaying) {
                  player.pause();
                } else {
                  player.play();
                }
              } else {
                player.playTrack(track);
              }
            },
          ),
          // Overflow menu: includes Add to playlist (when enabled) and the
          // original onMorePressed action as "More..." so existing callers
          // keep working.
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) async {
              if (value == 'add_playlist') {
                final svc = Provider.of<AudioPlayerService>(context, listen: false);
                final names = svc.getPlaylistNames();

                String? selected;
                if (names.isEmpty) {
                  selected = '__create_new__';
                } else {
                  selected = await showDialog<String?>(
                    context: context,
                    builder: (ctx) {
                      return SimpleDialog(
                        title: const Text('Thêm vào playlist'),
                        children: [
                          ...names.map((n) => SimpleDialogOption(onPressed: () => Navigator.pop(ctx, n), child: Text(n))),
                          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, '__create_new__'), child: const Text('Tạo playlist mới...')),
                          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, null), child: const Text('Hủy')),
                        ],
                      );
                    },
                  );
                }

                if (selected == null) return;

                if (selected == '__create_new__') {
                  final name = await showDialog<String?>(
                    context: context,
                    builder: (ctx) {
                      final ctrl = TextEditingController();
                      return AlertDialog(
                        title: const Text('Tạo playlist mới'),
                        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Tên playlist')),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Hủy')),
                          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Tạo')),
                        ],
                      );
                    },
                  );
                  if (name == null || name.isEmpty) return;
                  final ok = await svc.createPlaylist(name);
                  if (!ok) {
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể tạo playlist (tên đã tồn tại hoặc không hợp lệ)')));
                    return;
                  }
                  await svc.addTrackToNamedPlaylist(name, track);
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã tạo và thêm vào "$name"')));
                } else {
                  await svc.addTrackToNamedPlaylist(selected, track);
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã thêm vào "$selected"')));
                }
              } else if (value == 'more') {
                if (onMorePressed != null) onMorePressed!();
              }
            },
            itemBuilder: (ctx) {
              final items = <PopupMenuEntry<String>>[];
              if (showAddToPlaylist) {
                items.add(const PopupMenuItem(value: 'add_playlist', child: Text('Thêm vào playlist')));
              }
              if (onMorePressed != null) {
                items.add(const PopupMenuItem(value: 'more', child: Text('Khác...')));
              }
              return items;
            },
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
