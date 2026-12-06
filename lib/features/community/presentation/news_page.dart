import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../data/community_repository.dart';
import '../domain/news_item.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  final List<NewsItem> _items = [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _requestInProgress = false;
  bool _failedAppend = false;
  String? _error;

  bool get _hasMore => _items.length < _total;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    if (_requestInProgress || (append && !_hasMore)) return;
    _requestInProgress = true;
    _failedAppend = false;
    setState(() {
      if (append) {
        _loadingMore = true;
      } else {
        _loading = true;
      }
      _error = null;
    });
    try {
      final result = await _repository.listNews(page: append ? _page + 1 : 1);
      if (!mounted) return;
      setState(() {
        if (!append) _items.clear();
        final known = _items.map((item) => item.id).toSet();
        _items.addAll(result.items.where((item) => known.add(item.id)));
        _page = result.page;
        _total = result.total;
      });
    } on ApiException catch (error) {
      _failedAppend = append;
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      _failedAppend = append;
      if (mounted) {
        setState(() => _error = 'No fue posible cargar las noticias.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _open(NewsItem news) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NewsDetailPage(auth: widget.auth, newsId: news.id),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Noticias')),
    body: _loading && _items.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _items.isEmpty
        ? _NewsError(message: _error!, onRetry: _load)
        : _items.isEmpty
        ? const Center(child: Text('No hay noticias disponibles.'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount:
                  _items.length + (_hasMore ? 1 : 0) + (_error != null ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (_error != null && index == 0) {
                  return _InlineError(
                    message: _error!,
                    onRetry: () => _load(append: _failedAppend),
                  );
                }
                final itemIndex = index - (_error != null ? 1 : 0);
                if (itemIndex == _items.length) {
                  return Center(
                    child: TextButton(
                      onPressed: _loadingMore
                          ? null
                          : () => _load(append: true),
                      child: Text(
                        _loadingMore ? 'Cargando…' : 'Cargar más noticias',
                      ),
                    ),
                  );
                }
                final item = _items[itemIndex];
                return _NewsCard(news: item, onTap: () => _open(item));
              },
            ),
          ),
  );
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.news, required this.onTap});

  final NewsItem news;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_imageUri(news.imageUrl) case final uri?)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              uri.toString(),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _NewsImageFallback(),
            ),
          ),
        const SizedBox(height: 12),
        Text(news.title, style: Theme.of(context).textTheme.titleMedium),
        if (news.date case final date?) ...[
          const SizedBox(height: 4),
          Text(date, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (news.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(news.description, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ],
    ),
  );
}

class NewsDetailPage extends StatefulWidget {
  const NewsDetailPage({required this.auth, required this.newsId, super.key});

  final AuthController auth;
  final int newsId;

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  late Future<NewsItem> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.newsDetail(widget.newsId);
  }

  void _retry() {
    setState(() => _future = _repository.newsDetail(widget.newsId));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalle de noticia')),
    body: FutureBuilder<NewsItem>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _NewsError(
            message: snapshot.error is ApiException
                ? (snapshot.error! as ApiException).message
                : 'No fue posible cargar el detalle de la noticia.',
            onRetry: _retry,
          );
        }
        final news = snapshot.requireData;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_imageUri(news.imageUrl) case final uri?)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  uri.toString(),
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _NewsImageFallback(),
                ),
              ),
            const SizedBox(height: 16),
            Text(news.title, style: Theme.of(context).textTheme.headlineSmall),
            if (news.date case final date?) ...[
              const SizedBox(height: 8),
              Text(date, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            Text(
              news.content?.trim().isNotEmpty == true
                  ? news.content!
                  : news.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        );
      },
    ),
  );
}

Uri? _imageUri(String? value) {
  final uri = Uri.tryParse(value ?? '');
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  return uri;
}

class _NewsImageFallback extends StatelessWidget {
  const _NewsImageFallback();

  @override
  Widget build(BuildContext context) => Container(
    height: 160,
    color: Theme.of(context).colorScheme.surfaceContainer,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined),
  );
}

class _NewsError extends StatelessWidget {
  const _NewsError({required this.message, required this.onRetry});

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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(
        Icons.error_outline,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(message),
      trailing: IconButton(
        tooltip: 'Reintentar',
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}
