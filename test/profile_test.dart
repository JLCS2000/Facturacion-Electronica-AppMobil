import 'dart:io';

import 'package:dio/dio.dart';
import 'package:face_app/app/theme.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:face_app/features/profile/data/photo_picker.dart';
import 'package:face_app/features/profile/data/profile_controller.dart';
import 'package:face_app/features/profile/domain/picked_photo.dart';
import 'package:face_app/features/profile/domain/user_profile.dart';
import 'package:face_app/features/profile/presentation/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show MemoryStore;

/// Respuesta simulada: estado HTTP y cuerpo. Estado -1 simula cancelación.
typedef Answer = (int, Map<String, dynamic>);

class FakePicker implements PhotoPicker {
  FakePicker([this.result = const PhotoPickCancelled()]);
  PhotoPickResult result;
  PickedPhoto? lost;
  final discarded = <PickedPhoto>[];

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async => result;
  @override
  Future<PickedPhoto?> recoverLost() async => lost;
  @override
  Future<void> discard(PickedPhoto photo) async => discarded.add(photo);
}

class Harness {
  Harness(this.answer);
  Answer Function(RequestOptions) answer;
  final seen = <RequestOptions>[];
  late final Dio dio;
  late final AuthController auth;

  List<RequestOptions> get uploads =>
      seen.where((o) => o.path == '/auth/me/foto').toList();

  Future<void> signIn() async {
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/apix'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          seen.add(options);
          final (status, data) = options.path == '/auth/login'
              ? (
                  200,
                  <String, dynamic>{
                    'ok': true,
                    'token': 'token-test',
                    'expira': DateTime.now()
                        .add(const Duration(hours: 1))
                        .toIso8601String(),
                    'debe_cambiar_clave': false,
                  },
                )
              : answer(options);
          if (status == -1) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.cancel,
              ),
            );
          }
          if (status >= 400) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: status,
                  data: data,
                ),
              ),
            );
          }
          handler.resolve(
            Response(requestOptions: options, statusCode: status, data: data),
          );
        },
      ),
    );
    auth = AuthController(
      api: ApiClient(baseUrl: 'https://example.test/apix', dio: dio),
      store: MemoryStore(),
      enrollment: '20242485',
    );
    await auth.login('a@example.test', 'clave');
  }

  void dispose() {
    auth.dispose();
    dio.close();
  }
}

const _me = <String, dynamic>{
  'ok': true,
  'usuario': {
    'nombre': 'Carlos',
    'apellido': 'Méndez',
    'correo': 'carlos@example.test',
    'matricula': '20242485',
  },
};

void main() {
  group('UserProfile', () {
    test('lee el objeto anidado `usuario` y foto_url', () {
      final p = UserProfile.fromResponse({
        'ok': true,
        'usuario': {
          'nombre': 'Carlos',
          'apellido': 'Méndez',
          'correo': 'c@example.test',
          'foto_url': 'https://example.test/f.jpg',
        },
      });
      expect(p!.displayName, 'Carlos Méndez');
      expect(p.initials, 'CM');
      expect(p.photoUrl, 'https://example.test/f.jpg');
    });

    test('acepta cuerpo plano y `foto`; sin datos devuelve null', () {
      expect(
        UserProfile.fromResponse({'correo': 'c@example.test', 'foto': '/f.jpg'})
            ?.photoUrl,
        '/f.jpg',
      );
      expect(UserProfile.fromResponse({'ok': true}), isNull);
    });

    test('sin nombre usa el correo para el nombre y las iniciales', () {
      final p = UserProfile.fromResponse({'correo': 'zeta@example.test'})!;
      expect(p.displayName, 'zeta@example.test');
      expect(p.initials, 'Z');
    });
  });

  group('PhotoFormats', () {
    test('determina el MIME por extensión sin distinguir mayúsculas', () {
      expect(PhotoFormats.mimeTypeFor('/c/a.JPG'), 'image/jpeg');
      expect(PhotoFormats.mimeTypeFor('/c/a.jpeg'), 'image/jpeg');
      expect(PhotoFormats.mimeTypeFor('/c/a.png'), 'image/png');
      expect(PhotoFormats.mimeTypeFor('/c/a.webp'), 'image/webp');
    });

    test('rechaza formatos no compatibles o sin extensión', () {
      expect(PhotoFormats.mimeTypeFor('/c/a.heic'), isNull);
      expect(PhotoFormats.mimeTypeFor('/c/a.gif'), isNull);
      expect(PhotoFormats.mimeTypeFor('/c/sin_extension'), isNull);
      expect(PhotoFormats.mimeTypeFor('/c/termina.'), isNull);
    });

    test('extrae el nombre del archivo en rutas POSIX y Windows', () {
      expect(PhotoFormats.fileNameOf('/a/b/foto.jpg'), 'foto.jpg');
      expect(PhotoFormats.fileNameOf(r'C:\a\b\foto.png'), 'foto.png');
    });
  });

  group('con archivo y API simulada', () {
    late Directory dir;
    late PickedPhoto photo;
    late Harness h;
    late FakePicker picker;
    late ProfileController c;
    var meResponse = _me;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('face_foto_');
      final file = File('${dir.path}/foto.jpg')..writeAsBytesSync([1, 2, 3]);
      photo = PickedPhoto(
        path: file.path,
        fileName: 'foto.jpg',
        mimeType: 'image/jpeg',
      );
      meResponse = _me;
      h = Harness((o) {
        if (o.path == '/auth/me') return (200, meResponse);
        return (
          200,
          {'ok': true, 'foto_url': 'https://example.test/apix/f/1.jpg'},
        );
      });
      await h.signIn();
      picker = FakePicker();
      c = ProfileController(auth: h.auth, picker: picker);
      await c.load();
    });

    tearDown(() {
      c.dispose();
      h.dispose();
      dir.deleteSync(recursive: true);
    });

    test('carga el perfil desde /auth/me con el token', () {
      expect(c.profile!.displayName, 'Carlos Méndez');
      expect(c.loadError, isNull);
      expect(h.seen.last.headers['Authorization'], 'token-test');
    });

    test('sube multipart con campo `foto`, MIME y token sin Bearer', () async {
      final ok = await c.upload(photo);
      expect(ok, isTrue);
      final request = h.uploads.single;
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], 'token-test');
      final form = request.data as FormData;
      expect(form.files.single.key, 'foto');
      expect(form.files.single.value.filename, 'foto.jpg');
      expect(
        form.files.single.value.contentType.toString(),
        contains('image/jpeg'),
      );
    });

    test(
      'muestra la foto que confirma el servidor y limpia la copia',
      () async {
        expect(c.profile!.photoUrl, isNull);
        await c.upload(photo);
        expect(c.profile!.photoUrl, 'https://example.test/apix/f/1.jpg');
        expect(c.photoRevision, 1);
        expect(c.photoNotice, 'Foto de perfil actualizada.');
        expect(c.photoNoticeIsSuccess, isTrue);
        expect(c.photoError, isNull);
        expect(c.uploading, isNull);
        expect(c.busy, isFalse);
        expect(picker.discarded, [photo]);
      },
    );

    test('si la respuesta no trae URL, consulta /auth/me', () async {
      h.answer = (o) {
        if (o.path == '/auth/me') {
          return (
            200,
            {
              'ok': true,
              'usuario': {
                'nombre': 'Carlos',
                'correo': 'c@example.test',
                'foto_url': 'https://example.test/apix/f/2.jpg',
              },
            },
          );
        }
        return (200, {'ok': true});
      };
      expect(await c.upload(photo), isTrue);
      expect(c.profile!.photoUrl, 'https://example.test/apix/f/2.jpg');
    });

    test('no finge éxito si el servidor nunca informa la foto', () async {
      h.answer = (o) =>
          o.path == '/auth/me' ? (200, meResponse) : (200, {'ok': true});
      expect(await c.upload(photo), isFalse);
      expect(c.profile!.photoUrl, isNull);
      expect(c.photoRevision, 0);
      expect(c.photoNotice, contains('no devolvió'));
      expect(c.photoNoticeIsSuccess, isFalse);
    });

    test('no permite subidas duplicadas mientras hay una en curso', () async {
      final first = c.upload(photo);
      expect(c.busy, isTrue);
      expect(await c.upload(photo), isFalse);
      await first;
      expect(h.uploads, hasLength(1));
    });

    test('413 y 415 muestran mensajes comprensibles', () async {
      h.answer = (_) => (413, {'ok': false});
      expect(await c.upload(photo), isFalse);
      expect(c.photoError, contains('demasiado grande'));
      h.answer = (_) => (415, {'ok': false});
      await c.upload(photo);
      expect(c.photoError, contains('formato'));
      expect(c.profile!.photoUrl, isNull);
    });

    test('un error 422 muestra el mensaje del servidor', () async {
      h.answer = (_) => (422, {'ok': false, 'error': 'Imagen no válida'});
      await c.upload(photo);
      expect(c.photoError, 'Imagen no válida');
    });

    test('429 informa la espera y no reintenta', () async {
      h.answer = (_) => (429, {'ok': false, 'reintentar_en': 12});
      await c.upload(photo);
      expect(c.photoError, contains('12 segundos'));
      expect(h.uploads, hasLength(1));
    });

    test('cancelar la subida no es un error', () async {
      h.answer = (_) => (-1, <String, dynamic>{});
      expect(await c.upload(photo), isFalse);
      expect(c.photoError, isNull);
      expect(c.photoNotice, 'Subida cancelada.');
      expect(c.busy, isFalse);
    });

    test('un 401 durante la subida cierra la sesión', () async {
      h.answer = (_) => (401, {'ok': false, 'error': 'Sesión vencida'});
      await c.upload(photo);
      expect(h.auth.signedIn, isFalse);
      expect(c.photoError, 'Sesión vencida');
    });

    test('un archivo inexistente produce un error legible', () async {
      final missing = PickedPhoto(
        path: '${dir.path}/no_existe.jpg',
        fileName: 'no_existe.jpg',
        mimeType: 'image/jpeg',
      );
      expect(await c.upload(missing), isFalse);
      expect(c.photoError, 'No fue posible leer la imagen seleccionada.');
      expect(h.uploads, isEmpty);
    });

    test('cancelar al elegir no deja error ni aviso', () async {
      final result = await c.pick(PhotoSource.gallery);
      expect(result, isA<PhotoPickCancelled>());
      expect(c.photoError, isNull);
      expect(c.photoNotice, isNull);
    });

    test('permiso denegado no es un error genérico', () async {
      picker.result = const PhotoPickFailed(
        PhotoPickFailure.cameraPermissionDenied,
        'No se concedió el permiso de la cámara.',
      );
      final result = await c.pick(PhotoSource.camera);
      expect((result as PhotoPickFailed).isPermission, isTrue);
      expect(c.photoError, isNull);
    });

    test('formato no compatible deja un mensaje', () async {
      picker.result = const PhotoPickFailed(
        PhotoPickFailure.unsupportedFormat,
        'Ese formato de imagen no es compatible.',
      );
      await c.pick(PhotoSource.gallery);
      expect(c.photoError, 'Ese formato de imagen no es compatible.');
    });
  });

  group('ProfilePage', () {
    late Harness h;
    late FakePicker picker;
    late ProfileController c;

    Future<void> open(WidgetTester tester) async {
      await tester.runAsync(() async {
        h = Harness((_) => (200, _me));
        await h.signIn();
        picker = FakePicker();
        c = ProfileController(auth: h.auth, picker: picker);
        await c.load();
      });
      addTearDown(() {
        c.dispose();
        h.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: ProfilePage(auth: h.auth, controller: c),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra datos del usuario y estado sin foto', (tester) async {
      await open(tester);
      expect(find.text('Carlos Méndez'), findsOneWidget);
      expect(find.text('Cambiar foto'), findsOneWidget);
      expect(find.text('Aún no tienes foto de perfil.'), findsOneWidget);
    });

    testWidgets('ofrece cámara y galería con su motivo', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cambiar foto'));
      await tester.pumpAndSettle();
      expect(find.text('Tomar foto'), findsOneWidget);
      expect(find.text('Elegir de la galería'), findsOneWidget);
      expect(find.text('Usa la cámara solo para esta foto'), findsOneWidget);
    });

    testWidgets('cancelar la selección no muestra diálogos ni errores', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Cambiar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elegir de la galería'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Error'), findsNothing);
      expect(h.uploads, isEmpty);
    });

    testWidgets('permiso de cámara denegado explica y ofrece la galería', (
      tester,
    ) async {
      await open(tester);
      picker.result = const PhotoPickFailed(
        PhotoPickFailure.cameraPermissionDenied,
        'No se concedió el permiso de la cámara.',
      );
      await tester.tap(find.text('Cambiar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tomar foto'));
      await tester.pumpAndSettle();
      expect(find.text('Permiso de cámara necesario'), findsOneWidget);
      expect(find.text('Elegir de la galería'), findsOneWidget);
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('la vista previa permite cancelar sin subir', (tester) async {
      await open(tester);
      const photo = PickedPhoto(
        path: '/no/existe/foto.jpg',
        fileName: 'foto.jpg',
        mimeType: 'image/jpeg',
      );
      picker.result = PhotoPicked(photo);
      await tester.tap(find.text('Cambiar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elegir de la galería'));
      await tester.pumpAndSettle();
      expect(find.text('Vista previa'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(h.uploads, isEmpty);
      expect(picker.discarded, [photo]);
    });

    testWidgets('un formato no compatible muestra el error en pantalla', (
      tester,
    ) async {
      await open(tester);
      picker.result = const PhotoPickFailed(
        PhotoPickFailure.unsupportedFormat,
        'Ese formato de imagen no es compatible. Elige una imagen JPG o PNG.',
      );
      await tester.tap(find.text('Cambiar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elegir de la galería'));
      await tester.pumpAndSettle();
      expect(find.text('Error'), findsOneWidget);
      expect(find.textContaining('no es compatible'), findsOneWidget);
    });
  });
}
