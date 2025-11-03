import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_database/firebase_database.dart';

class Comment {
  final String authorEmail;
  final String authorName;
  final String text;
  final int timestamp;

  Comment({required this.authorEmail, required this.authorName, required this.text, int? timestamp}) : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toJson() => {
        'authorEmail': authorEmail,
        'authorName': authorName,
        'text': text,
        'timestamp': timestamp,
      };

  static Comment fromJson(Map<String, dynamic> j) => Comment(
        authorEmail: j['authorEmail'] as String,
        authorName: j['authorName'] as String,
        text: j['text'] as String,
        timestamp: j['timestamp'] as int,
      );
}

/// CommentsService now supports live sync with Firebase Realtime Database at
/// path `comments/{trackId}`. If Firebase isn't available or writing fails,
/// it falls back to local SharedPreferences caching.
class CommentsService extends ChangeNotifier {
  static const _kCommentsKey = 'comments_by_track';
  final Map<String, List<Comment>> _comments = {};
  final Map<String, StreamSubscription<DatabaseEvent>> _listeners = {};

  CommentsService() {
    _loadLocal();
  }

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kCommentsKey);
    if (jsonStr == null) return;
    try {
      final decoded = json.decode(jsonStr) as Map<String, dynamic>;
      decoded.forEach((trackId, list) {
        final arr = (list as List).cast<Map<String, dynamic>>();
        _comments[trackId] = arr.map((e) => Comment.fromJson(e)).toList();
      });
      notifyListeners();
    } catch (_) {
      // ignore parsing errors
    }
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _comments.map((k, v) => MapEntry(k, v.map((c) => c.toJson()).toList()));
    await prefs.setString(_kCommentsKey, json.encode(map));
  }

  /// Returns a snapshot of cached comments for the track.
  List<Comment> getComments(String trackId) => List.unmodifiable(_comments[trackId] ?? []);

  /// Start listening to live comments for a track. This attaches a listener to
  /// `comments/{trackId}` and will update the local cache on child_added.
  void startListening(String trackId) {
    if (_listeners.containsKey(trackId)) return;
    try {
      final ref = FirebaseDatabase.instance.ref('comments/$trackId');
      final sub = ref.onChildAdded.listen((event) {
        try {
          final val = event.snapshot.value;
          if (val == null) return;
          final map = (val is Map) ? Map<String, dynamic>.from(val) : json.decode(json.encode(val)) as Map<String, dynamic>;
          final c = Comment.fromJson(map);
          final list = _comments.putIfAbsent(trackId, () => []);
          // avoid duplicates by timestamp+text
          if (!list.any((e) => e.timestamp == c.timestamp && e.text == c.text)) {
            list.add(c);
            notifyListeners();
            _saveLocal();
          }
        } catch (_) {}
      });
      _listeners[trackId] = sub;
    } catch (e) {
      // If Firebase not configured or permission denied, we silently ignore
      // live sync and rely on local cache.
      if (kDebugMode) print('CommentsService: startListening failed: $e');
    }
  }

  /// Stop listening to live updates for a track.
  void stopListening(String trackId) {
    final sub = _listeners.remove(trackId);
    sub?.cancel();
  }

  /// Add a comment: try writing to Realtime Database first, fall back to
  /// local-only storage if needed.
  Future<void> addComment(String trackId, Comment c) async {
    // update local cache immediately
    final list = _comments.putIfAbsent(trackId, () => []);
    list.add(c);
    notifyListeners();
    await _saveLocal();

    try {
      final ref = FirebaseDatabase.instance.ref('comments/$trackId').push();
      await ref.set(c.toJson());
    } catch (e) {
      // writing to Firebase failed; keep local copy and continue
      if (kDebugMode) print('CommentsService: addComment failed to write to Firebase: $e');
    }
  }

  @override
  void dispose() {
    for (final sub in _listeners.values) {
      sub.cancel();
    }
    _listeners.clear();
    super.dispose();
  }
}
