import '../../../core/network/api_exception.dart';

class ForumReply {
  const ForumReply({
    required this.id,
    required this.content,
    this.author,
    this.created,
  });

  final String id;
  final String content;
  final String? author;
  final String? created;

  factory ForumReply.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final content = json['contenido'];
    if ((rawId is! String && rawId is! num) ||
        content is! String ||
        content.trim().isEmpty) {
      throw const ApiException('La respuesta del foro no tiene datos válidos.');
    }
    return ForumReply(
      id: rawId.toString(),
      content: content,
      author: json['autor']?.toString(),
      created: json['creado']?.toString(),
    );
  }
}

class ForumQuestion {
  const ForumQuestion({
    required this.id,
    required this.title,
    required this.content,
    this.author,
    this.created,
    this.responseCount = 0,
    this.replies = const [],
  });

  final String id;
  final String title;
  final String content;
  final String? author;
  final String? created;
  final int responseCount;
  final List<ForumReply> replies;

  factory ForumQuestion.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final title = json['titulo'];
    final content = json['contenido'];
    if ((rawId is! String && rawId is! num) ||
        title is! String ||
        title.trim().isEmpty ||
        content is! String ||
        content.trim().isEmpty) {
      throw const ApiException('La pregunta recibida no tiene datos válidos.');
    }
    final rawReplies = json['respuestas'];
    final replies = rawReplies == null
        ? const <ForumReply>[]
        : rawReplies is List
        ? rawReplies
              .map((item) {
                if (item is! Map<String, dynamic>) {
                  throw const ApiException(
                    'La lista contiene una respuesta inválida.',
                  );
                }
                return ForumReply.fromJson(item);
              })
              .toList(growable: false)
        : throw const ApiException('La lista de respuestas no es válida.');
    final rawResponseCount = json['total_respuestas'];
    if (rawResponseCount != null && rawResponseCount is! num) {
      throw const ApiException(
        'La cantidad de respuestas no tiene un formato válido.',
      );
    }
    return ForumQuestion(
      id: rawId.toString(),
      title: title.trim(),
      content: content,
      author: json['autor']?.toString(),
      created: json['creado']?.toString(),
      responseCount: rawResponseCount is num
          ? rawResponseCount.toInt()
          : replies.length,
      replies: replies,
    );
  }
}
