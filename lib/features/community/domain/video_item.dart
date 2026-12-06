class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    this.youtubeCode,
    this.url,
    this.embed,
    this.thumbnail,
  });

  final String id;
  final String title;
  final String? youtubeCode;
  final String? url;
  final String? embed;
  final String? thumbnail;

  Uri? get playbackUri {
    if (youtubeCode case final code?
        when RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(code)) {
      return Uri.https('www.youtube.com', '/watch', {'v': code});
    }
    for (final value in [url, embed]) {
      final parsed = Uri.tryParse(value ?? '');
      if (parsed != null &&
          parsed.scheme == 'https' &&
          _youtubeHosts.contains(parsed.host.toLowerCase())) {
        return parsed;
      }
    }
    return null;
  }

  static const _youtubeHosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'youtu.be',
    'www.youtube-nocookie.com',
    'youtube-nocookie.com',
  };

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final title = json['nombre'];
    if (rawId == null || title is! String || title.trim().isEmpty) {
      throw const FormatException('Video sin identificador o nombre.');
    }
    return VideoItem(
      id: rawId.toString(),
      title: title.trim(),
      youtubeCode: json['codigo_youtube']?.toString(),
      url: json['url']?.toString(),
      embed: json['embed']?.toString(),
      thumbnail: json['miniatura']?.toString(),
    );
  }
}
