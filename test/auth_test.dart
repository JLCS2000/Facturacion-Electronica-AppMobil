import 'package:dio/dio.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/core/network/api_exception.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:face_app/features/auth/data/session_store.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements SessionStore {
  Map<String, dynamic>? value;
  @override
  Future<void> clear() async {
    value = null;
  }

  @override
  Future<Map<String, dynamic>?> read() async =>
      value == null ? null : Map.of(value!);
  @override
  Future<void> write(Map<String, dynamic> value) async {
    this.value = Map.of(value);
  }
}

void main() {
  late Dio dio;
  late ApiClient api;
  late MemoryStore store;
  late AuthController auth;
  final seen = <RequestOptions>[];
  var failLogin = false;
  var failMe = false;
  setUp(() {
    seen.clear();
    failLogin = false;
    failMe = false;
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/apix'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          seen.add(options);
          if ((options.path == '/auth/login' && failLogin) ||
              (options.path == '/auth/me' && failMe)) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  data: {'ok': false, 'error': 'No autorizado'},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          }
          final data = options.path == '/auth/login'
              ? {
                  'ok': true,
                  'token': 'token-test',
                  'expira': DateTime.now()
                      .add(const Duration(hours: 1))
                      .toIso8601String(),
                  'debe_cambiar_clave': true,
                }
              : {'ok': true};
          handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: data),
          );
        },
      ),
    );
    api = ApiClient(baseUrl: 'https://example.test/apix', dio: dio);
    store = MemoryStore();
    auth = AuthController(api: api, store: store, enrollment: '20242485');
  });
  tearDown(() {
    auth.dispose();
    dio.close();
  });

  test(
    'login utiliza matrícula y conserva el cambio obligatorio al restaurar',
    () async {
      await auth.login('a@example.test', 'temporal');
      expect(seen.first.headers['Authorization'], '20242485');
      expect(auth.mustChangePassword, isTrue);
      final restored = AuthController(
        api: api,
        store: store,
        enrollment: '20242485',
      );
      await restored.restore();
      expect(restored.signedIn, isTrue);
      expect(restored.mustChangePassword, isTrue);
      expect(seen.last.headers['Authorization'], 'token-test');
      await restored.changePassword('', 'clave-nueva');
      expect(restored.mustChangePassword, isFalse);
      expect(store.value!['debeCambiarClave'], isFalse);
      expect(seen.last.data, {'nueva': 'clave-nueva'});
      restored.dispose();
    },
  );
  test('401 en login no borra sesión; 401 autenticado sí la borra', () async {
    await auth.login('a@example.test', 'temporal');
    failLogin = true;
    await expectLater(
      auth.login('a@example.test', 'incorrecta'),
      throwsA(isA<ApiException>()),
    );
    expect(auth.signedIn, isTrue);
    failMe = true;
    await expectLater(
      api.request(
        'GET',
        '/auth/me',
        credential: 'token-test',
        authenticated: true,
      ),
      throwsA(isA<ApiException>()),
    );
    expect(auth.signedIn, isFalse);
    expect(store.value, isNull);
  });
  test('no inicia sesión si no se configuró matrícula', () async {
    final missing = AuthController(api: api, store: store, enrollment: '');
    await expectLater(
      missing.login('a@example.test', 'clave'),
      throwsA(isA<ApiException>()),
    );
    expect(seen, isEmpty);
    missing.dispose();
  });

  test(
    'las peticiones públicas autenticadas con matrícula aceptan filtros',
    () async {
      await auth.enrollmentRequest(
        'GET',
        '/noticias',
        queryParameters: {'pagina': 2, 'por_pagina': 10},
      );

      expect(seen.last.headers['Authorization'], '20242485');
      expect(seen.last.queryParameters, {'pagina': 2, 'por_pagina': 10});
      expect(auth.signedIn, isFalse);
    },
  );
}
