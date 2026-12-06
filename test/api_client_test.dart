import 'dart:io';

import 'package:dio/dio.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late ApiClient api;
  final requests = <RequestOptions>[];

  setUp(() {
    requests.clear();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/apix'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'ok': true},
            ),
          );
        },
      ),
    );
    api = ApiClient(baseUrl: 'https://example.test/apix', dio: dio);
  });

  tearDown(() => dio.close());

  test('request preserves query parameters and Authorization', () async {
    await api.request(
      'GET',
      '/noticias',
      credential: 'matricula-test',
      queryParameters: {'pagina': 2, 'por_pagina': 10},
    );

    expect(requests.single.queryParameters, {'pagina': 2, 'por_pagina': 10});
    expect(requests.single.headers['Authorization'], 'matricula-test');
  });

  test('upload sends the file and additional multipart fields', () async {
    final directory = await Directory.systemTemp.createTemp('face_upload_');
    final file = File('${directory.path}\\foto.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    addTearDown(() => directory.delete(recursive: true));

    await api.upload(
      '/facturas/factura-1/adjuntos',
      credential: 'token-test',
      fieldName: 'archivo',
      filePath: file.path,
      fileName: 'foto.jpg',
      mimeType: 'image/jpeg',
      fields: {'categoria': 'foto', 'descripcion': 'Recibo'},
      authenticated: true,
    );

    final request = requests.single;
    expect(request.headers['Authorization'], 'token-test');
    final form = request.data as FormData;
    expect(form.files.single.key, 'archivo');
    expect(form.files.single.value.filename, 'foto.jpg');
    expect(form.fields.map((field) => [field.key, field.value]).toList(), [
      ['categoria', 'foto'],
      ['descripcion', 'Recibo'],
    ]);
  });

  test(
    'upload rejects a text field that collides with the file field',
    () async {
      await expectLater(
        api.upload(
          '/facturas/factura-1/adjuntos',
          credential: 'token-test',
          fieldName: 'archivo',
          filePath: 'unused.jpg',
          fileName: 'foto.jpg',
          mimeType: 'image/jpeg',
          fields: {'archivo': 'duplicado'},
        ),
        throwsArgumentError,
      );
    },
  );
}
