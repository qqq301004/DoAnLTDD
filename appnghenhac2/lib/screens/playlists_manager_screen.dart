import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import 'playlist_screen.dart';

class PlaylistsManagerScreen extends StatefulWidget {
  const PlaylistsManagerScreen({super.key});

  @override
  State<PlaylistsManagerScreen> createState() => _PlaylistsManagerScreenState();
}

class _PlaylistsManagerScreenState extends State<PlaylistsManagerScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _createPlaylist(BuildContext context) async {
    final name = await showDialog<String?>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('🎵 Tạo playlist mới', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: _controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Nhập tên playlist...',
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white30),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.purpleAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Hủy', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            child: const Text('Tạo', style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
    _controller.clear();
    if (name != null && name.isNotEmpty) {
      final svc = Provider.of<AudioPlayerService>(context, listen: false);
      final ok = await svc.createPlaylist(name);
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tên playlist đã tồn tại hoặc không hợp lệ'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<AudioPlayerService>(context);
    final names = svc.getPlaylistNames();

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎧 Quản lý Playlist'),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFF111118),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.purpleAccent,
        icon: const Icon(Icons.add),
        label: const Text('Tạo Playlist'),
        onPressed: () => _createPlaylist(context),
      ),
      body: names.isEmpty
          ? const _EmptyPlaylists()
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: names.length,
              itemBuilder: (context, idx) {
                final name = names[idx];
                final count = svc.getPlaylistTrackIds(name).length;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1E2C), Color(0xFF14141A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.25),
                        offset: const Offset(0, 2),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [Colors.purpleAccent, Colors.deepPurple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(Icons.queue_music, color: Colors.white, size: 28),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    subtitle: Text(
                      '$count bài hát',
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    onTap: () async {
                      final tracks = svc.getPlaylistTracks(name);
                      if (tracks.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Playlist rỗng')),
                        );
                        return;
                      }
                      svc.setPlaylist(tracks, startIndex: 0);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PlaylistScreen()),
                      );
                    },
                    trailing: PopupMenuButton<String>(
                      color: const Color(0xFF1E1E2C),
                      icon: const Icon(Icons.more_vert, color: Colors.white70),
                      onSelected: (v) async {
                        if (v == 'open') {
                          final tracks = svc.getPlaylistTracks(name);
                          if (tracks.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Playlist rỗng')),
                            );
                            return;
                          }
                          svc.setPlaylist(tracks, startIndex: 0);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PlaylistScreen()),
                          );
                        } else if (v == 'rename') {
                          final newName = await showDialog<String?>(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: const Color(0xFF1E1E2C),
                              title: const Text('Đổi tên playlist',
                                  style: TextStyle(color: Colors.white)),
                              content: TextField(
                                controller: _controller,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'Tên mới...',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  focusedBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.purpleAccent),
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, null),
                                  child: const Text('Hủy',
                                      style: TextStyle(color: Colors.white70)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(
                                      context, _controller.text.trim()),
                                  child: const Text('Lưu',
                                      style: TextStyle(
                                          color: Colors.purpleAccent)),
                                ),
                              ],
                            ),
                          );
                          _controller.clear();
                          if (newName != null && newName.isNotEmpty) {
                            final ok = await svc.renamePlaylist(name, newName);
                            if (!ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Không thể đổi tên (tên đã tồn tại?)')),
                              );
                            }
                          }
                        } else if (v == 'delete') {
                          final conf = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: const Color(0xFF1E1E2C),
                              title: const Text('Xóa playlist',
                                  style: TextStyle(color: Colors.white)),
                              content: Text('Bạn có chắc muốn xóa "$name"?',
                                  style:
                                      const TextStyle(color: Colors.white70)),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Hủy',
                                      style: TextStyle(color: Colors.white60)),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Xóa',
                                      style: TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          );
                          if (conf == true) await svc.deletePlaylist(name);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'open', child: Text('Mở playlist')),
                        PopupMenuItem(value: 'rename', child: Text('Đổi tên')),
                        PopupMenuItem(
                            value: 'delete',
                            child: Text('Xóa',
                                style: TextStyle(color: Colors.redAccent))),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyPlaylists extends StatelessWidget {
  const _EmptyPlaylists();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.queue_music, size: 100, color: Colors.white30),
            SizedBox(height: 20),
            Text(
              'Chưa có playlist nào 🎶',
              style: TextStyle(color: Colors.white70, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              'Nhấn nút + để tạo playlist mới!',
              style: TextStyle(color: Colors.purpleAccent, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
