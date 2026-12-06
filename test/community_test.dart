import 'dart:async';

import 'package:dio/dio.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/core/network/api_exception.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:face_app/features/community/data/community_repository.dart';
import 'package:face_app/features/community/domain/video_item.dart';
import 'package:face_app/features/community/presentation/forum_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show MemoryStore;

void main() {
  late Dio dio;
  late AuthController auth;
  late CommunityRepository repository;
  final requests = <RequestOptions>[];
  var includeNewsContent = true;
  Completer<void>? requestGate;

  setUp(() async {
    requests.clear();
    includeNewsContent = true;
    requestGate = null;
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/apix'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final Map<String, Object?> data;
          if (options.path == '/auth/login') {
            data = {
              'ok': true,
              'token': 'token-test',
              'expira': DateTime.now()
                  .add(const Duration(hours: 1))
                  .toIso8601String(),
              'debe_cambiar_clave': false,
            };
          } else if (options.path == '/noticias' && options.method == 'GET') {
            data = {
              'ok': true,
              'total': 1,
              'pagina': 1,
              'noticias': [
                {
                  'id': 7,
                  'titulo': 'Actualización fiscal',
                  'descripcion': 'Resumen',
                },
              ],
            };
          } else if (options.path == '/noticias/7') {
            data = {
              'ok': true,
              'noticia': {
                'id': 7,
                'titulo': 'Actualización fiscal',
                'descripcion': 'Resumen',
                if (includeNewsContent) 'contenido': 'Texto completo',
              },
            };
          } else if (options.path == '/videos') {
            data = {
              'ok': true,
              'videos': [
                {
                  'id': 4,
                  'nombre': 'Guía e-CF',
                  'codigo_youtube': 'abcDEF12345',
                  'miniatura': 'https://img.example.test/video.jpg',
                },
              ],
            };
          } else if (options.path == '/foro/preguntas' &&
              options.method == 'GET') {
            data = {
              'ok': true,
              'total': 1,
              'preguntas': [
                {
                  'id': 10,
                  'titulo': '¿Cómo emitir?',
                  'contenido': 'Necesito ayuda.',
                  'total_respuestas': 1,
                },
              ],
            };
          } else if (options.path == '/foro/preguntas/10') {
            data = {
              'ok': true,
              'pregunta': {
                'id': 10,
                'titulo': '¿Cómo emitir?',
                'contenido': 'Necesito ayuda.',
                'total_respuestas': 1,
                'respuestas': [
                  {
                    'id': 11,
                    'contenido': 'Consulta la guía.',
                    'autor': 'Equipo',
                  },
                ],
              },
            };
          } else {
            data = {'ok': true};
          }
          final response = Response(
            requestOptions: options,
            statusCode: options.method == 'POST' ? 201 : 200,
            data: data,
          );
          if (options.path == '/foro/preguntas' &&
              options.method == 'POST' &&
              requestGate != null) {
            requestGate!.future.then((_) => handler.resolve(response));
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    auth = AuthController(
      api: ApiClient(baseUrl: 'https://example.test/apix', dio: dio),
      store: MemoryStore(),
      enrollment: '20242485',
    );
    await auth.login('user@example.test', 'password');
    requests.clear();
    repository = CommunityRepository(auth);
  });

  tearDown(() {
    auth.dispose();
    dio.close();
  });

  test(
    'noticias usa matrícula, paginación y contenido completo del detalle',
    () async {
      final page = await repository.listNews(page: 1);
      final detail = await repository.newsDetail(7);

      expect(page.items.single.title, 'Actualización fiscal');
      expect(page.total, 1);
      expect(page.page, 1);
      expect(detail.content, 'Texto completo');
      expect(requests.first.queryParameters['pagina'], 1);
      expect(requests.first.headers['Authorization'], '20242485');
      expect(requests.last.path, '/noticias/7');
      expect(requests.last.headers['Authorization'], '20242485');
    },
  );

  test(
    'detalle no muestra la descripción como sustituto del contenido',
    () async {
      includeNewsContent = false;

      await expectLater(repository.newsDetail(7), throwsA(isA<ApiException>()));
    },
  );

  test('videos entrega miniatura y una URI de reproducción validada', () async {
    final videos = await repository.listVideos();

    expect(videos.single.thumbnail, 'https://img.example.test/video.jpg');
    expect(
      videos.single.playbackUri.toString(),
      'https://www.youtube.com/watch?v=abcDEF12345',
    );
    expect(requests.single.headers['Authorization'], '20242485');
    expect(
      const VideoItem(
        id: 'bad',
        title: 'Video',
        url: 'https://elsewhere.test',
      ).playbackUri,
      isNull,
    );
  });

  test(
    'foro carga detalle y envía pregunta y respuesta con el token',
    () async {
      final page = await repository.listQuestions(page: 1);
      final detail = await repository.questionDetail('10');
      await repository.createQuestion(
        title: 'Nueva pregunta',
        content: 'Contenido',
      );
      await repository.createReply(questionId: '10', content: 'Respuesta');

      expect(page.questions.single.id, '10');
      expect(page.page, 1);
      expect(detail.replies.single.content, 'Consulta la guía.');
      expect(requests.first.path, '/foro/preguntas');
      expect(requests.first.queryParameters['pagina'], 1);
      expect(requests.first.headers['Authorization'], '20242485');
      final posts = requests
          .where((request) => request.method == 'POST')
          .toList();
      expect(posts, hasLength(2));
      expect(posts.first.path, '/foro/preguntas');
      expect(posts.first.headers['Authorization'], 'token-test');
      expect(posts.first.data, {
        'titulo': 'Nueva pregunta',
        'contenido': 'Contenido',
      });
      expect(posts.last.path, '/foro/preguntas/10/respuestas');
      expect(posts.last.headers['Authorization'], 'token-test');
      expect(posts.last.data, {'contenido': 'Respuesta'});
    },
  );

  testWidgets(
    'el formulario valida y evita publicar dos veces mientras carga',
    (tester) async {
      requestGate = Completer<void>();
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => CreateQuestionPage(auth: auth),
                    ),
                  ),
                  child: const Text('Abrir formulario'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir formulario'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Publicar pregunta'));
      await tester.pump();
      expect(find.text('Escribe un título para la pregunta.'), findsOneWidget);
      expect(
        requests.where(
          (request) =>
              request.method == 'POST' && request.path == '/foro/preguntas',
        ),
        isEmpty,
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Nueva pregunta',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Contenido útil',
      );
      await tester.tap(find.text('Publicar pregunta'));
      await tester.pump(const Duration(milliseconds: 100));

      final submit = tester.widget<FilledButton>(
        find.byType(FilledButton).last,
      );
      expect(submit.onPressed, isNull);
      expect(
        requests
            .where(
              (request) =>
                  request.method == 'POST' && request.path == '/foro/preguntas',
            )
            .length,
        1,
      );

      requestGate!.complete();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
