import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import 'player_screen.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  @override
  Widget build(BuildContext context) {
    final player = Provider.of<AudioPlayerService>(context);
    final list = player.playlist;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple.shade800,
        title: const Text(
          'Playlist của bạn',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Xáo trộn',
            icon: Icon(
              player.isShuffle ? Icons.shuffle_on : Icons.shuffle,
              color: Colors.white,
            ),
            onPressed: () => player.toggleShuffle(),
          ),
          IconButton(
            tooltip: 'Lặp lại',
            icon: Icon(
              player.isRepeatOne ? Icons.repeat_one_on : Icons.repeat,
              color: Colors.white,
            ),
            onPressed: () => player.toggleRepeat(),
          ),
          if (list.isNotEmpty)
            IconButton(
              tooltip: 'Xóa toàn bộ playlist',
              icon: const Icon(Icons.delete_forever, color: Colors.white),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Xóa playlist'),
                    content: const Text('Bạn có chắc muốn xóa toàn bộ playlist?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (ok == true) await player.clearPlaylist();
              },
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade800, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: list.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.queue_music, size: 80, color: Colors.white24),
                      SizedBox(height: 18),
                      Text(
                        'Playlist trống',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Thêm vài bài hát vào playlist để bắt đầu nghe.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  // Header: Số bài hát + nút Phát tất cả
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${list.length} bài hát',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: () {
                            player.setPlaylist(list, startIndex: 0);
                          },
                          icon: const Icon(Icons.play_arrow, color: Colors.white),
                          label: const Text('Phát tất cả', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),

                  // Danh sách có thể reorder
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        itemCount: list.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            final item = list.removeAt(oldIndex);
                            list.insert(newIndex, item);
                            player.updatePlaylist(list);
                          });
                        },
                        itemBuilder: (context, index) {
                          final t = list[index];
                          final isCurrent = player.current?.id == t.id;

                          return Dismissible(
                            key: ValueKey(t.id),
                            background: Container(
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => player.removeFromPlaylist(t),
                            child: Card(
                              color: Colors.grey[900],
                              key: ValueKey('card-${t.id}'),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: t.artwork != null
                                      ? Image.network(t.artwork!, width: 56, height: 56, fit: BoxFit.cover)
                                      : Container(
                                          width: 56,
                                          height: 56,
                                          // ignore: deprecated_member_use
                                          color: primary.withOpacity(0.12),
                                          child: Center(
                                            child: Text(
                                              t.title.isNotEmpty ? t.title[0].toUpperCase() : '?',
                                              style: TextStyle(fontWeight: FontWeight.bold, color: primary),
                                            ),
                                          ),
                                        ),
                                ),
                                title: Text(
                                  t.title,
                                  style: TextStyle(
                                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                                    color: isCurrent ? primary : Colors.white,
                                  ),
                                ),
                                subtitle: Text(
                                  t.artist,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        isCurrent && player.isPlaying ? Icons.pause_circle : Icons.play_circle,
                                        color: primary,
                                        size: 30,
                                      ),
                                      onPressed: () async {
                                        if (player.current?.id == t.id) {
                                          player.isPlaying ? await player.pause() : await player.play();
                                        } else {
                                          player.setPlaylist(list, startIndex: index);
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => PlayerScreen(track: t)),
                                          );
                                        }
                                      },
                                    ),
                                    const Icon(Icons.drag_handle, color: Colors.grey),
                                  ],
                                ),
                                onTap: () {
                                  player.setPlaylist(list, startIndex: index);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => PlayerScreen(track: t)),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
