import 'dart:io';

import 'package:dio/dio.dart';
import 'package:face_app/core/media/photo_picker.dart';
import 'package:face_app/core/media/picked_photo.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:face_app/features/invoices/data/invoice_attachments_controller.dart';
import 'package:face_app/features/invoices/data/invoices_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show MemoryStore;

class _PhotoPicker implements PhotoPicker {
  final discarded = <PickedPhoto>[];

  @override
  Future<void> discard(PickedPhoto photo) async => discarded.add(photo);

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      const PhotoPickCancelled();

  @override
  Future<PickedPhoto?> recoverLost() async => null;
}

void main() {
  late Dio dio;
  late AuthController auth;
  late InvoicesRepository repository;
  final requests = <RequestOptions>[];
  var attachments = <Map<String, dynamic>>[];

  setUp(() async {
    requests.clear();
    attachments = [
      {
        'id': 'attachment-1',
        'categoria': 'foto',
        'descripcion': 'Recibo',
        'url': 'https://example.test/archivos/1',
        'mime': 'image/jpeg',
        'tamano': 128,
      },
    ];
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/apix'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final Object? data;
          final int status;
          if (options.path == '/auth/login') {
            status = 200;
            data = {
              'ok': true,
              'token': 'token-test',
              'expira': DateTime.now()
                  .add(const Duration(hours: 1))
                  .toIso8601String(),
              'debe_cambiar_clave': false,
            };
          } else if (options.path == '/facturas') {
            status = 200;
            data = {
              'ok': true,
              'total': 1,
              'pagina': 2,
              'facturas': [
                {
                  'id': 'invoice-1',
                  'ncf': 'E310000000001',
                  'tipo_ecf': '31',
                  'fecha_emision': '2026-12-01',
                  'total': 100,
                  'estado_dgii': 'aceptado',
                },
              ],
            };
          } else if (options.path.endsWith('/adjuntos') &&
              options.method == 'POST') {
            status = 201;
            data = {'ok': true, 'adjunto': attachments.first};
          } else if (options.path.endsWith('/adjuntos')) {
            status = 200;
            data = {'ok': true, 'adjuntos': attachments};
          } else {
            status = 200;
            data = {'ok': true};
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
    await auth.login('user@example.test', 'password');
    repository = InvoicesRepository(auth);
  });

  tearDown(() {
    auth.dispose();
    dio.close();
  });

  test('lista facturas del servidor usando página y token', () async {
    final page = await repository.list(page: 2);

    expect(page.invoices.single.id, 'invoice-1');
    expect(page.page, 2);
    final request = requests.last;
    expect(request.path, '/facturas');
    expect(request.queryParameters['pagina'], 2);
    expect(request.headers['Authorization'], 'token-test');
  });

  test(
    'sube y vuelve a consultar el adjunto de la factura seleccionada',
    () async {
      final directory = await Directory.systemTemp.createTemp('face_invoice_');
      final file = File('${directory.path}\\foto.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      addTearDown(() => directory.delete(recursive: true));
      final picker = _PhotoPicker();
      final controller = InvoiceAttachmentsController(
        auth: auth,
        invoiceId: 'invoice-1',
        picker: picker,
        repository: repository,
      );
      addTearDown(controller.dispose);
      await controller.load();
      final photo = PickedPhoto(
        path: file.path,
        fileName: 'foto.jpg',
        mimeType: 'image/jpeg',
      );

      expect(await controller.upload(photo, description: 'Recibo'), isTrue);
      final post = requests.singleWhere(
        (request) =>
            request.method == 'POST' &&
            request.path == '/facturas/invoice-1/adjuntos',
      );
      expect(post.path, '/facturas/invoice-1/adjuntos');
      expect(post.headers['Authorization'], 'token-test');
      final form = post.data as FormData;
      expect(form.files.single.key, 'archivo');
      expect(form.fields.map((field) => [field.key, field.value]).toList(), [
        ['categoria', 'foto'],
        ['descripcion', 'Recibo'],
      ]);
      expect(
        controller.attachments.single.url,
        'https://example.test/archivos/1',
      );
      expect(picker.discarded, [photo]);
      expect(
        requests
            .where(
              (request) =>
                  request.method == 'POST' &&
                  request.path == '/facturas/invoice-1/adjuntos',
            )
            .length,
        1,
      );
    },
  );
}
