import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/banner_carousel.dart';
import '../services/audio_player_service.dart';
import '../widgets/app_title.dart';
import '../services/sample_data.dart';
import '../widgets/track_tile.dart';
import 'player_screen.dart';
import '../models/track.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String searchQuery = '';

  /// 🔹 Loại bỏ dấu tiếng Việt
  String _normalize(String text) {
    const vietMap = {
      'a': 'áàảãạăắằẳẵặâấầẩẫậ',
      'e': 'éèẻẽẹêếềểễệ',
      'i': 'íìỉĩị',
      'o': 'óòỏõọôốồổỗộơớờởỡợ',
      'u': 'úùủũụưứừửữự',
      'y': 'ýỳỷỹỵ',
      'd': 'đ'
    };
    var result = text.toLowerCase();
    vietMap.forEach((non, accented) {
      for (var c in accented.split('')) {
        result = result.replaceAll(c, non);
      }
    });
    return result;
  }

  /// 🔹 Tính Levenshtein distance để tìm bài sai chính tả nhẹ
  int _levenshtein(String a, String b) {
    final la = a.length, lb = b.length;
    if (la == 0) return lb;
    if (lb == 0) return la;
    final dp = List.generate(la + 1, (_) => List<int>.filled(lb + 1, 0));
    for (var i = 0; i <= la; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= lb; j++) {
      dp[0][j] = j;
    }

    for (var i = 1; i <= la; i++) {
      for (var j = 1; j <= lb; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost
        ].reduce((v, e) => v < e ? v : e);
      }
    }
    return dp[la][lb];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final player = Provider.of<AudioPlayerService>(context, listen: false);
      player.setPlaylist(sampleTracks);
    });
    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = Provider.of<AudioPlayerService>(context);
    final q = _normalize(searchQuery.trim());

    final filteredTracks = (q.isEmpty
        ? sampleTracks
        : sampleTracks.where((t) {
            final title = _normalize(t.title);
            final artist = _normalize(t.artist);
            if (title.contains(q) || artist.contains(q)) return true;
            final dt = _levenshtein(title, q);
            final da = _levenshtein(artist, q);
            final threshold = (q.length * 0.4).ceil();
            return dt <= threshold || da <= threshold;
          }).toList());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const AppTitle(),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade800, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 100),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: BannerCarousel(
                assetImages: [
                  'assets/images/banner.jpg',
                  'assets/images/tải xuống.jpg',
                  'assets/images/1d5b7f172194383.Y3JvcCwxNDMzLDExMjEsMjgzLDA.jpg'
                ],
                height: 180,
                interval: Duration(seconds: 4),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.words,
                autocorrect: true,
                enableSuggestions: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tìm bài hát hoặc ca sĩ...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white10,
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => searchQuery = v),
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                searchQuery.isEmpty
                    ? "🎧 Bài hát nổi bật"
                    : "Kết quả tìm kiếm cho: \"$searchQuery\"",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            ...filteredTracks.map((t) => TrackTile(
                  track: t,
                  titleColor: Colors.white,
                  subtitleColor: Colors.white70,
                  showAddToPlaylist: true,
                  onTap: () {
                    player.setPlaylist(sampleTracks,
                        startIndex: sampleTracks.indexOf(t));
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlayerScreen(track: t),
                      ),
                    );
                  },
                  onMorePressed: () => _showSongOptions(context, t),
                )),
          ],
        ),
      ),
      bottomNavigationBar: player.current == null
          ? null
          : GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => PlayerScreen(track: player.current!)),
              ),
              child: Container(
                height: 75,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade700, Colors.black87],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(150),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: player.current!.artwork ?? '',
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          width: 55,
                          height: 55,
                          color: Colors.deepPurple.shade400,
                          child: const Icon(Icons.music_note,
                              color: Colors.white, size: 30),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            player.current!.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            player.current!.artist,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        player.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_fill,
                        color: Colors.white,
                        size: 40,
                      ),
                      onPressed: () =>
                          player.isPlaying ? player.pause() : player.play(),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
    );
  }

  /// 🔹 Hiển thị menu Bottom Sheet cho từng bài
  void _showSongOptions(BuildContext context, Track track) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.playlist_add, color: Colors.white),
              title:
                  const Text('Thêm vào Playlist', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showAddToPlaylistDialog(context, track);
              },
            ),
            ListTile(
              leading: const Icon(Icons.download, color: Colors.white),
              title: const Text('Tải về', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đang tải bài hát...')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Dialog thêm bài vào playlist
  void _showAddToPlaylistDialog(BuildContext context, Track track) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text('Thêm vào playlist', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Bạn muốn thêm bài hát này vào playlist nào?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã thêm vào playlist Yêu thích!')),
              );
            },
            child: const Text('Yêu thích', style: TextStyle(color: Colors.purpleAccent)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
