import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/track.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math' as math;
import '../services/sample_data.dart';

class AudioPlayerService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  Track? _current;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  List<Track> _playlist = [];
  Set<String> _favorites = {};
  Map<String, List<String>> _namedPlaylists = {}; // name -> list of track ids
  bool _shuffle = false;
  bool _repeatOne = false;

  AudioPlayerService() {
    _player.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
      notifyListeners();
    });
    _player.onPositionChanged.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _player.onDurationChanged.listen((dur) {
      _duration = dur;
      notifyListeners();
    });
    // onPlayerComplete may be exposed differently depending on audioplayers version,
    // some versions use onPlayerComplete, older used onPlayerStateChanged to detect completion.
    try {
      _player.onPlayerComplete.listen((_) {
        _handleTrackComplete();
      });
    } catch (_) {}

    _loadFavs();
    _loadNamedPlaylists();
  }

  // getters
  Track? get current => _current;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  List<Track> get playlist => List.unmodifiable(_playlist);
  List<Track> get favoritesList => sampleTracks.where((t) => _favorites.contains(t.id)).toList();
  bool isFavorite(Track t) => _favorites.contains(t.id);
  bool get isShuffle => _shuffle;
  bool get isRepeatOne => _repeatOne;

  // playlist management
  void setPlaylist(List<Track> tracks, {int startIndex = 0}) {
    _playlist = List.from(tracks);
    if (tracks.isNotEmpty) {
      playTrack(tracks[startIndex]);
    }
    notifyListeners();
  }

  Future<void> playTrack(Track track) async {
    _current = track;
    try {
      await _player.stop();
    } catch (_) {}

    // If path starts with assets/ treat as Asset, otherwise URL
    if (track.url.startsWith('assets/')) {
      final assetPath = track.url.substring('assets/'.length);
      await _player.play(AssetSource(assetPath));
    } else {
      await _player.play(UrlSource(track.url));
    }
    notifyListeners();
  }

  Future<void> play() async {
    await _player.resume();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> seek(Duration pos) async {
    await _player.seek(pos);
  }

  Future<void> next() async {
    if (_playlist.isEmpty || _current == null) return;
    if (_shuffle) {
      if (_playlist.length == 1) {
        await playTrack(_playlist[0]);
        return;
      }
      var rnd = math.Random();
      int nextIdx = rnd.nextInt(_playlist.length);
      final curIdx = _playlist.indexWhere((t) => t.id == _current!.id);
      while (nextIdx == curIdx) {
        nextIdx = rnd.nextInt(_playlist.length);
      }
      await playTrack(_playlist[nextIdx]);
    } else {
      final idx = _playlist.indexWhere((t) => t.id == _current!.id);
      final nextIdx = (idx + 1) % _playlist.length;
      await playTrack(_playlist[nextIdx]);
    }
  }

  Future<void> previous() async {
    if (_playlist.isEmpty || _current == null) return;
    final idx = _playlist.indexWhere((t) => t.id == _current!.id);
    final prevIdx = (idx - 1) < 0 ? _playlist.length - 1 : idx - 1;
    await playTrack(_playlist[prevIdx]);
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _repeatOne = !_repeatOne;
    notifyListeners();
  }

  void _handleTrackComplete() async {
    if (_repeatOne && _current != null) {
      await playTrack(_current!);
      return;
    }
    if (_shuffle) {
      if (_playlist.isEmpty) return;
      if (_playlist.length == 1) {
        await playTrack(_playlist[0]);
        return;
      }
      var rnd = math.Random();
      int nextIdx = rnd.nextInt(_playlist.length);
      final curIdx = _current == null ? -1 : _playlist.indexWhere((t) => t.id == _current!.id);
      while (nextIdx == curIdx) {
        nextIdx = rnd.nextInt(_playlist.length);
      }
      await playTrack(_playlist[nextIdx]);
      return;
    }
    await next();
  }

  // favorites using SharedPreferences
  Future<void> _loadFavs() async {
    final sp = await SharedPreferences.getInstance();
    final jsonStr = sp.getString('favorites_v1');
    if (jsonStr != null) {
      final list = json.decode(jsonStr) as List<dynamic>;
      _favorites = list.map((e) => e.toString()).toSet();
    }
    notifyListeners();
  }

  Future<void> _saveFavs() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('favorites_v1', json.encode(_favorites.toList()));
  }

  Future<void> _loadNamedPlaylists() async {
    final sp = await SharedPreferences.getInstance();
    final jsonStr = sp.getString('named_playlists_v1');
    if (jsonStr != null) {
      try {
        final decoded = json.decode(jsonStr) as Map<String, dynamic>;
        _namedPlaylists = decoded.map((k, v) => MapEntry(k, List<String>.from(v as List)));
      } catch (_) {
        _namedPlaylists = {};
      }
    }
    notifyListeners();
  }

  Future<void> _saveNamedPlaylists() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('named_playlists_v1', json.encode(_namedPlaylists));
  }

  Map<String, List<String>> get namedPlaylists => Map.unmodifiable(_namedPlaylists);

  Future<void> createNamedPlaylist(String name) async {
    if (_namedPlaylists.containsKey(name)) return;
    _namedPlaylists[name] = [];
    await _saveNamedPlaylists();
    notifyListeners();
  }

  Future<void> renameNamedPlaylist(String oldName, String newName) async {
    if (!_namedPlaylists.containsKey(oldName)) return;
    if (_namedPlaylists.containsKey(newName)) return; // avoid overwrite
    final list = _namedPlaylists.remove(oldName)!;
    _namedPlaylists[newName] = list;
    await _saveNamedPlaylists();
    notifyListeners();
  }

  Future<void> deleteNamedPlaylist(String name) async {
    if (!_namedPlaylists.containsKey(name)) return;
    _namedPlaylists.remove(name);
    await _saveNamedPlaylists();
    notifyListeners();
  }

  Future<void> addToNamedPlaylist(String name, Track t) async {
    final list = _namedPlaylists[name] ?? [];
    if (!list.contains(t.id)) {
      list.add(t.id);
      _namedPlaylists[name] = list;
      await _saveNamedPlaylists();
      notifyListeners();
    }
  }

  // Backwards-compatible API expected by UI code
  Future<bool> createPlaylist(String name) async {
    if (_namedPlaylists.containsKey(name)) return false;
    await createNamedPlaylist(name);
    return true;
  }

  List<String> getPlaylistNames() {
    return _namedPlaylists.keys.toList();
  }

  List<String> getPlaylistTrackIds(String name) {
    return List.unmodifiable(_namedPlaylists[name] ?? []);
  }

  List<Track> getPlaylistTracks(String name) {
    final ids = _namedPlaylists[name] ?? [];
    final found = <Track>[];
    for (final id in ids) {
      final matches = sampleTracks.where((t) => t.id == id);
      if (matches.isNotEmpty) found.add(matches.first);
    }
    return found;
  }

  Future<bool> renamePlaylist(String oldName, String newName) async {
    if (!_namedPlaylists.containsKey(oldName)) return false;
    if (_namedPlaylists.containsKey(newName)) return false;
    await renameNamedPlaylist(oldName, newName);
    return true;
  }

  Future<void> deletePlaylist(String name) async {
    await deleteNamedPlaylist(name);
  }

  Future<void> addTrackToNamedPlaylist(String name, Track t) async {
    await addToNamedPlaylist(name, t);
  }

  Future<void> removeFromNamedPlaylist(String name, Track t) async {
    final list = _namedPlaylists[name];
    if (list == null) return;
    list.remove(t.id);
    _namedPlaylists[name] = list;
    await _saveNamedPlaylists();
    notifyListeners();
  }

  void toggleFavorite(Track t) {
    if (_favorites.contains(t.id)) {
      _favorites.remove(t.id);
    } else {
      _favorites.add(t.id);
    }
    _saveFavs();
    notifyListeners();
  }

  /// Replace the current playlist without automatically starting playback.
  void updatePlaylist(List<Track> tracks) {
    _playlist = List.from(tracks);
    if (_current != null && !_playlist.any((t) => t.id == _current!.id)) {
      _current = null;
      _isPlaying = false;
    }
    notifyListeners();
  }

  /// Remove a track from the playlist. If it was currently playing, stop playback.
  Future<void> removeFromPlaylist(Track t) async {
    final wasCurrent = _current != null && _current!.id == t.id;
    _playlist.removeWhere((x) => x.id == t.id);
    if (wasCurrent) {
      await stop();
      _current = null;
    }
    notifyListeners();
  }

  /// Clear the entire playlist and stop playback.
  Future<void> clearPlaylist() async {
    _playlist = [];
    await stop();
    _current = null;
    notifyListeners();
  }
}
