import 'package:dio/dio.dart';
import 'package:face_app/app/home_page.dart';
import 'package:face_app/app/theme.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show MemoryStore;

void main() {
  testWidgets('inicio muestra estados pendientes y abre emisión', (
    tester,
  ) async {
    final dio = Dio();
    final auth = AuthController(
      api: ApiClient(baseUrl: 'https://example.test', dio: dio),
      store: MemoryStore(),
      enrollment: '123',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: HomePage(auth: auth),
      ),
    );
    expect(find.text('Resumen de facturación'), findsOneWidget);
    expect(
      find.text(
        'Los indicadores estarán disponibles al integrar el dashboard.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Emitir factura'));
    await tester.pumpAndSettle();
    expect(find.text('Módulo pendiente de implementación.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones de cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Cambiar clave'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
    dio.close();
  });
}
