import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../data/community_repository.dart';
import '../domain/video_item.dart';

class VideosPage extends StatefulWidget {
  const VideosPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<VideosPage> createState() => _VideosPageState();
}

class _VideosPageState extends State<VideosPage> {
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  final List<VideoItem> _videos = [];
  bool _loading = true;
  bool _requestInProgress = false;
  String? _error;
  String? _openingVideoId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final videos = await _repository.listVideos();
      if (mounted) {
        setState(() {
          _videos
            ..clear()
            ..addAll(videos);
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'No fue posible cargar los videos.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _play(VideoItem video) async {
    final uri = video.playbackUri;
    if (uri == null) {
      _showMessage('Este video no tiene un enlace de reproducción válido.');
      return;
    }
    setState(() => _openingVideoId = video.id);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _showMessage('No se pudo abrir el reproductor para este video.');
      }
    } on Exception {
      if (mounted) {
        _showMessage('No se pudo abrir el reproductor para este video.');
      }
    } finally {
      if (mounted) setState(() => _openingVideoId = null);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Videos')),
    body: _loading && _videos.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _videos.isEmpty
        ? _VideoError(message: _error!, onRetry: _load)
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount:
                  _videos.length +
                  (_videos.isEmpty ? 1 : 0) +
                  (_error != null ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (_error != null && index == 0) {
                  return _VideoError(message: _error!, onRetry: _load);
                }
                final videoIndex = index - (_error != null ? 1 : 0);
                if (_videos.isEmpty) {
                  return const SizedBox(
                    height: 240,
                    child: Center(child: Text('No hay videos disponibles.')),
                  );
                }
                final video = _videos[videoIndex];
                return _VideoCard(
                  video: video,
                  opening: _openingVideoId == video.id,
                  onPlay: () => _play(video),
                );
              },
            ),
          ),
  );
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.video,
    required this.opening,
    required this.onPlay,
  });

  final VideoItem video;
  final bool opening;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final thumbnail = Uri.tryParse(video.thumbnail ?? '');
    final usableThumbnail =
        thumbnail != null &&
        thumbnail.scheme == 'https' &&
        thumbnail.host.isNotEmpty;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: usableThumbnail
                  ? Image.network(
                      thumbnail.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _ThumbnailFallback(),
                    )
                  : const _ThumbnailFallback(),
            ),
          ),
          const SizedBox(height: 12),
          Text(video.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: opening ? null : onPlay,
            icon: opening
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(opening ? 'Abriendo reproductor…' : 'Reproducir video'),
          ),
        ],
      ),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainer,
    alignment: Alignment.center,
    child: const Icon(Icons.video_library_outlined, size: 40),
  );
}

class _VideoError extends StatelessWidget {
  const _VideoError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}
