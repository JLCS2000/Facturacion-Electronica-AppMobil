import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../data/community_repository.dart';
import '../domain/forum_question.dart';
import 'forum_question_page.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  final List<ForumQuestion> _questions = [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _requestInProgress = false;
  bool _failedAppend = false;
  String? _error;

  bool get _hasMore => _questions.length < _total;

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
      final result = await _repository.listQuestions(
        page: append ? _page + 1 : 1,
      );
      if (!mounted) return;
      setState(() {
        if (!append) _questions.clear();
        final known = _questions.map((question) => question.id).toSet();
        _questions.addAll(
          result.questions.where((question) => known.add(question.id)),
        );
        _page = result.page;
        _total = result.total;
      });
    } on ApiException catch (error) {
      _failedAppend = append;
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      _failedAppend = append;
      if (mounted) {
        setState(() => _error = 'No fue posible cargar las preguntas.');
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

  Future<void> _create() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CreateQuestionPage(auth: widget.auth)),
    );
    if (!mounted || created != true) return;
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pregunta publicada.')));
    }
  }

  Future<void> _open(ForumQuestion question) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            ForumQuestionPage(auth: widget.auth, questionId: question.id),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Foro')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _create,
      icon: const Icon(Icons.add),
      label: const Text('Preguntar'),
    ),
    body: _loading && _questions.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _questions.isEmpty
        ? _ForumError(message: _error!, onRetry: _load)
        : _questions.isEmpty
        ? const Center(child: Text('Todavía no hay preguntas.'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount:
                  _questions.length +
                  (_hasMore ? 1 : 0) +
                  (_error != null ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (_error != null && index == 0) {
                  return _ForumInlineError(
                    message: _error!,
                    onRetry: () => _load(append: _failedAppend),
                  );
                }
                final itemIndex = index - (_error != null ? 1 : 0);
                if (itemIndex == _questions.length) {
                  return Center(
                    child: TextButton(
                      onPressed: _loadingMore
                          ? null
                          : () => _load(append: true),
                      child: Text(
                        _loadingMore ? 'Cargando…' : 'Cargar más preguntas',
                      ),
                    ),
                  );
                }
                final question = _questions[itemIndex];
                return _QuestionCard(
                  question: question,
                  onTap: () => _open(question),
                );
              },
            ),
          ),
  );
}

class CreateQuestionPage extends StatefulWidget {
  const CreateQuestionPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<CreateQuestionPage> createState() => _CreateQuestionPageState();
}

class _CreateQuestionPageState extends State<CreateQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await _repository.createQuestion(
        title: _title.text,
        content: _content.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'No fue posible publicar la pregunta.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nueva pregunta')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Título'),
            textCapitalization: TextCapitalization.sentences,
            validator: (value) => value?.trim().isNotEmpty == true
                ? null
                : 'Escribe un título para la pregunta.',
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _content,
            decoration: const InputDecoration(labelText: 'Pregunta'),
            textCapitalization: TextCapitalization.sentences,
            minLines: 5,
            maxLines: 10,
            validator: (value) => value?.trim().isNotEmpty == true
                ? null
                : 'Escribe el contenido de la pregunta.',
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            _ForumErrorText(message: error),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Publicar pregunta'),
          ),
        ],
      ),
    ),
  );
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question, required this.onTap});

  final ForumQuestion question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(question.content, maxLines: 3, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Text(
          '${question.author ?? 'Estudiante'} · '
          '${question.responseCount} respuestas',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _ForumError extends StatelessWidget {
  const _ForumError({required this.message, required this.onRetry});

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
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}

class _ForumErrorText extends StatelessWidget {
  const _ForumErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}

class _ForumInlineError extends StatelessWidget {
  const _ForumInlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Expanded(child: Text(message)),
        IconButton(
          tooltip: 'Reintentar',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
  );
}
