import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../models/track.dart';
import '../services/audio_player_service.dart';
import '../services/comments_service.dart';
import '../services/auth_service.dart';

class PlayerScreen extends StatefulWidget {
  final Track track;
  const PlayerScreen({super.key, required this.track});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  final TextEditingController _commentController = TextEditingController();
  late PageController _pageController;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 20));
    _rotationController.repeat();
    _pageController = PageController();
    _pageController.addListener(() {
      final newIndex = _pageController.page?.round() ?? 0;
      if (newIndex != _pageIndex) {
        setState(() {
          _pageIndex = newIndex;
        });
      }
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _rotationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return '${d.inHours > 0 ? '${two(d.inHours)}:' : ''}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final player = Provider.of<AudioPlayerService>(context);
    player.isPlaying ? _rotationController.forward() : _rotationController.stop();

    // Track hiện tại
    final track = player.current ?? widget.track;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade800, Colors.black87],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  children: [
                    // --- Page 0: Player UI ---
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),
                          // 🌀 Đĩa nhạc xoay
                          AnimatedBuilder(
                            animation: _rotationController,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _rotationController.value * 2 * math.pi,
                                child: child,
                              );
                            },
                            child: Container(
                              width: 260,
                              height: 260,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Colors.black54, Colors.black],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha((0.4 * 255).round()),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: ClipOval(
                                  child: Builder(builder: (context) {
                                    final art = track.artwork;
                                    if (art != null && art.isNotEmpty) {
                                      if (art.startsWith('http') || art.startsWith('https')) {
                                        return Image.network(
                                          art,
                                          fit: BoxFit.cover,
                                          errorBuilder: (ctx, err, st) => Container(
                                            color: Colors.deepPurple.shade400,
                                            child: Center(
                                              child: Text(
                                                track.title.isNotEmpty ? track.title[0].toUpperCase() : '?',
                                                style: const TextStyle(
                                                  fontSize: 96,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      } else if (art.startsWith('assets/')) {
                                        return Image.asset(
                                          art,
                                          fit: BoxFit.cover,
                                        );
                                      }
                                      // Unknown scheme - try network with error handling
                                      return Image.network(
                                        art,
                                        fit: BoxFit.cover,
                                        errorBuilder: (ctx, err, st) => Container(
                                          color: Colors.deepPurple.shade400,
                                          child: Center(
                                            child: Text(
                                              track.title.isNotEmpty ? track.title[0].toUpperCase() : '?',
                                              style: const TextStyle(
                                                fontSize: 96,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }

                                    return Container(
                                      color: Colors.deepPurple.shade400,
                                      child: Center(
                                        child: Text(
                                          track.title.isNotEmpty ? track.title[0].toUpperCase() : '?',
                                          style: const TextStyle(
                                            fontSize: 96,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 🎵 Tiêu đề & nghệ sĩ
                          Text(
                            track.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            track.artist,
                            style: TextStyle(
                              color: Colors.white.withAlpha((0.7 * 255).round()),
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ⏱ Thanh tiến trình
                          SliderTheme(
                            data: SliderThemeData(
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              overlayShape: SliderComponentShape.noOverlay,
                              trackHeight: 3,
                              activeTrackColor: Colors.purpleAccent,
                              inactiveTrackColor: Colors.white24,
                            ),
                            child: Slider(
                              min: 0,
                              max: player.duration.inMilliseconds
                                  .toDouble()
                                  .clamp(1.0, double.infinity),
                              value: player.position.inMilliseconds
                                  .toDouble()
                                  .clamp(0.0, player.duration.inMilliseconds
                                      .toDouble()
                                      .clamp(1.0, double.infinity)),
                              onChanged: (v) =>
                                  player.seek(Duration(milliseconds: v.round())),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_format(player.position),
                                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                              Text(_format(player.duration),
                                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // 🎧 Nút điều khiển
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  onPressed: player.previous,
                                  icon: const Icon(Icons.skip_previous_rounded),
                                  iconSize: 40,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => player.toggleShuffle(),
                                  icon: Icon(
                                    Icons.shuffle,
                                    color: player.isShuffle
                                        ? Colors.purpleAccent
                                        : Colors.white70,
                                  ),
                                  iconSize: 28,
                                ),
                                const SizedBox(width: 12),
                                InkWell(
                                  borderRadius: BorderRadius.circular(50),
                                  onTap: () {
                                    if (player.isPlaying) {
                                      player.pause();
                                      _rotationController.stop();
                                    } else {
                                      player.play();
                                      _rotationController.repeat();
                                    }
                                  },
                                  child: Icon(
                                    player.isPlaying
                                        ? Icons.pause_circle_filled_rounded
                                        : Icons.play_circle_fill_rounded,
                                    color: Colors.white,
                                    size: 80,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  onPressed: () => player.toggleRepeat(),
                                  icon: Icon(
                                    player.isRepeatOne
                                        ? Icons.repeat_one
                                        : Icons.repeat,
                                    color: player.isRepeatOne
                                        ? Colors.purpleAccent
                                        : Colors.white70,
                                  ),
                                  iconSize: 28,
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: player.next,
                                  icon: const Icon(Icons.skip_next_rounded),
                                  iconSize: 40,
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // ❤️ Nút yêu thích
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurpleAccent,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () => player.toggleFavorite(track),
                            icon: Icon(
                              player.isFavorite(track) ? Icons.favorite : Icons.favorite_border,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Yêu thích',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),

                    // --- Page 1: Lyrics ---
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const Text('Lyrics', style: TextStyle(color: Colors.white, fontSize: 18)),
                          const SizedBox(height: 12),
                          Container(
                            height: 400,
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: track.lyrics == null || track.lyrics!.trim().isEmpty
                                ? const Center(child: Text('Không có lời cho bài hát này', style: TextStyle(color: Colors.white54)))
                                : SelectableText(
                                    track.lyrics!,
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),

                    // --- Page 2: Comments ---
                    Consumer<CommentsService>(builder: (context, commentsSvc, _) {
                      final comments = commentsSvc.getComments(track.id);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const Text('Bình luận', style: TextStyle(color: Colors.white, fontSize: 18)),
                          const SizedBox(height: 12),
                          Expanded(
                            child: comments.isEmpty
                                ? const Center(child: Text('Chưa có bình luận nào', style: TextStyle(color: Colors.white54)))
                                : ListView.builder(
                                    itemCount: comments.length,
                                    itemBuilder: (context, i) {
                                      final c = comments[i];
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(c.authorName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        subtitle: Text(c.text, style: const TextStyle(color: Colors.white70)),
                                      );
                                    },
                                  ),
                          ),
                          const SizedBox(height: 8),
                          Consumer<AuthService>(builder: (context, auth, _) {
                            final isAuth = auth.isAuthenticated;
                            return Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.newline,
                                    textCapitalization: TextCapitalization.sentences,
                                    autocorrect: true,
                                    enableSuggestions: true,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: isAuth ? 'Viết bình luận...' : 'Đăng nhập để bình luận',
                                      hintStyle: const TextStyle(color: Colors.white54),
                                      filled: true,
                                      fillColor: Colors.white12,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                    ),
                                    enabled: isAuth,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: isAuth
                                      ? () async {
                                          final text = _commentController.text.trim();
                                          if (text.isEmpty) return;
                                          final authorEmail = auth.currentUserEmail ?? '';
                                          final authorName = auth.currentUserDisplayName ?? authorEmail;
                                          await Provider.of<CommentsService>(context, listen: false)
                                              .addComment(track.id, Comment(authorEmail: authorEmail, authorName: authorName, text: text));
                                          _commentController.clear();
                                        }
                                      : null,
                                  child: const Text('Gửi'),
                                )
                              ],
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              // Page indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDot(0),
                  const SizedBox(width: 8),
                  _buildDot(1),
                  const SizedBox(width: 8),
                  _buildDot(2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int idx) {
    return Container(
      width: _pageIndex == idx ? 12 : 8,
      height: _pageIndex == idx ? 12 : 8,
      decoration: BoxDecoration(
        color: _pageIndex == idx ? Colors.purpleAccent : Colors.white24,
        shape: BoxShape.circle,
      ),
    );
  }
}
