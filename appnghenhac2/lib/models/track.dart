class Track {
  final String id;
  final String title;
  final String artist;
  final String url; // url stream hoặc link mp3
  final String? artwork; // optional hình bìa
  final String? lyrics; // optional lyrics

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    this.artwork,
    this.lyrics,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'url': url,
    'artwork': artwork,
    'lyrics': lyrics,
  };

  factory Track.fromJson(Map<String,dynamic> json) => Track(
    id: json['id'],
    title: json['title'],
    artist: json['artist'],
    url: json['url'],
    artwork: json['artwork'],
    lyrics: json['lyrics'],
  );
}
