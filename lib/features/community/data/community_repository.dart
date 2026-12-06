import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/forum_question.dart';
import '../domain/news_item.dart';
import '../domain/video_item.dart';

class NewsPageResult {
  const NewsPageResult({
    required this.items,
    required this.total,
    required this.page,
  });

  final List<NewsItem> items;
  final int total;
  final int page;
}

class ForumPageResult {
  const ForumPageResult({
    required this.questions,
    required this.total,
    required this.page,
  });

  final List<ForumQuestion> questions;
  final int total;
  final int page;
}

class CommunityRepository {
  CommunityRepository(this._auth);

  final AuthController _auth;

  Future<NewsPageResult> listNews({
    required int page,
    int pageSize = 10,
  }) async {
    final data = await _auth.enrollmentRequest(
      'GET',
      '/noticias',
      queryParameters: {'pagina': page, 'por_pagina': pageSize},
    );
    final rawNews = data['noticias'];
    if (rawNews is! List) {
      throw const ApiException('La respuesta no incluye la lista de noticias.');
    }
    final items = rawNews
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ApiException('La lista contiene una noticia inválida.');
          }
          return NewsItem.fromJson(item);
        })
        .toList(growable: false);
    final total = data['total'];
    final responsePage = data['pagina'];
    if (total is! num || responsePage is! num) {
      throw const ApiException('La paginación de noticias no es válida.');
    }
    return NewsPageResult(
      items: items,
      total: total.toInt(),
      page: responsePage.toInt(),
    );
  }

  Future<NewsItem> newsDetail(int id) async {
    final data = await _auth.enrollmentRequest('GET', '/noticias/$id');
    final rawNews = data['noticia'] ?? data;
    if (rawNews is! Map<String, dynamic>) {
      throw const ApiException('El detalle de noticia no es válido.');
    }
    final news = NewsItem.fromJson(rawNews, fallbackId: id);
    if (news.content?.trim().isNotEmpty != true) {
      throw const ApiException('El detalle no incluye el contenido completo.');
    }
    return news;
  }

  Future<List<VideoItem>> listVideos() async {
    final data = await _auth.enrollmentRequest('GET', '/videos');
    final rawVideos = data['videos'];
    if (rawVideos is! List) {
      throw const ApiException('La respuesta no incluye la lista de videos.');
    }
    return rawVideos
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ApiException('La lista contiene un video inválido.');
          }
          try {
            return VideoItem.fromJson(item);
          } on FormatException {
            throw const ApiException('La lista contiene un video inválido.');
          }
        })
        .toList(growable: false);
  }

  Future<ForumPageResult> listQuestions({
    required int page,
    String? search,
  }) async {
    final data = await _auth.enrollmentRequest(
      'GET',
      '/foro/preguntas',
      queryParameters: {
        'pagina': page,
        if (search != null && search.trim().isNotEmpty) 'buscar': search.trim(),
      },
    );
    final rawQuestions = data['preguntas'];
    final total = data['total'];
    if (rawQuestions is! List || total is! num) {
      throw const ApiException(
        'La respuesta del foro no tiene formato válido.',
      );
    }
    final questions = rawQuestions
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ApiException(
              'La lista contiene una pregunta inválida.',
            );
          }
          return ForumQuestion.fromJson(item);
        })
        .toList(growable: false);
    return ForumPageResult(
      questions: questions,
      total: total.toInt(),
      page: page,
    );
  }

  Future<ForumQuestion> questionDetail(String id) async {
    final data = await _auth.enrollmentRequest(
      'GET',
      '/foro/preguntas/${Uri.encodeComponent(id)}',
    );
    final rawQuestion = data['pregunta'];
    if (rawQuestion is! Map<String, dynamic>) {
      throw const ApiException('El detalle de la pregunta no es válido.');
    }
    return ForumQuestion.fromJson(rawQuestion);
  }

  Future<void> createQuestion({
    required String title,
    required String content,
  }) async {
    final data = await _auth.authenticatedRequest(
      'POST',
      '/foro/preguntas',
      data: {'titulo': title.trim(), 'contenido': content.trim()},
    );
    if (data['ok'] != true) {
      throw const ApiException('El servidor no confirmó la pregunta.');
    }
  }

  Future<void> createReply({
    required String questionId,
    required String content,
  }) async {
    final data = await _auth.authenticatedRequest(
      'POST',
      '/foro/preguntas/${Uri.encodeComponent(questionId)}/respuestas',
      data: {'contenido': content.trim()},
    );
    if (data['ok'] != true) {
      throw const ApiException('El servidor no confirmó la respuesta.');
    }
  }
}
