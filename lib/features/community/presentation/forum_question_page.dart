import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../data/community_repository.dart';
import '../domain/forum_question.dart';

class ForumQuestionPage extends StatefulWidget {
  const ForumQuestionPage({
    required this.auth,
    required this.questionId,
    super.key,
  });

  final AuthController auth;
  final String questionId;

  @override
  State<ForumQuestionPage> createState() => _ForumQuestionPageState();
}

class _ForumQuestionPageState extends State<ForumQuestionPage> {
  late final CommunityRepository _repository = CommunityRepository(widget.auth);
  final _replyController = TextEditingController();
  final _replyFormKey = GlobalKey<FormState>();
  ForumQuestion? _question;
  bool _loading = true;
  bool _requestInProgress = false;
  bool _submitting = false;
  String? _error;
  String? _replyError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final question = await _repository.questionDetail(widget.questionId);
      if (mounted) setState(() => _question = question);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'No fue posible cargar esta pregunta.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitReply() async {
    if (_submitting || !(_replyFormKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _submitting = true;
      _replyError = null;
    });
    try {
      await _repository.createReply(
        questionId: widget.questionId,
        content: _replyController.text,
      );
      _replyController.clear();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Respuesta publicada.')));
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _replyError = error.message);
    } on Exception {
      if (mounted) {
        setState(() => _replyError = 'No fue posible publicar la respuesta.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pregunta')),
    body: _loading && _question == null
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _question == null
        ? _DetailError(message: _error!, onRetry: _load)
        : _question == null
        ? const Center(child: Text('No se encontró la pregunta.'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  _DetailInlineError(message: _error!, onRetry: _load),
                _QuestionDetail(question: _question!),
                const SizedBox(height: 16),
                Text(
                  'Respuestas (${_question!.responseCount})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (_question!.replies.isEmpty)
                  const AppCard(child: Text('Todavía no hay respuestas.'))
                else
                  ..._question!.replies.map(
                    (reply) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ReplyCard(reply: reply),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Responder',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Form(
                  key: _replyFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _replyController,
                        decoration: const InputDecoration(
                          labelText: 'Escribe tu respuesta',
                          alignLabelWithHint: true,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 6,
                        validator: (value) => value?.trim().isNotEmpty == true
                            ? null
                            : 'La respuesta no puede estar vacía.',
                      ),
                      if (_replyError case final error?) ...[
                        const SizedBox(height: 8),
                        Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _submitting ? null : _submitReply,
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Publicar respuesta'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
  );
}

class _QuestionDetail extends StatelessWidget {
  const _QuestionDetail({required this.question});

  final ForumQuestion question;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(question.content),
        const SizedBox(height: 12),
        Text(
          question.author ?? 'Estudiante',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _ReplyCard extends StatelessWidget {
  const _ReplyCard({required this.reply});

  final ForumReply reply;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reply.content),
        const SizedBox(height: 8),
        Text(
          reply.author ?? 'Estudiante',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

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

class _DetailInlineError extends StatelessWidget {
  const _DetailInlineError({required this.message, required this.onRetry});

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
