import 'package:dio/dio.dart';
import 'package:face_app/app/face_app.dart';
import 'package:face_app/core/network/api_client.dart';
import 'package:face_app/features/auth/data/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'auth_test.dart' show MemoryStore;

void main() {
  testWidgets('el acceso muestra registro y recuperación', (tester) async {
    final dio = Dio();
    final auth = AuthController(
      api: ApiClient(baseUrl: 'https://example.test', dio: dio),
      store: MemoryStore(),
      enrollment: '123',
    );
    await tester.pumpWidget(FaceApp(controller: auth));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsWidgets);
    expect(find.text('Crear cuenta'), findsOneWidget);
    await tester.tap(find.text('Olvidé mi clave'));
    await tester.pumpAndSettle();
    expect(find.text('Recuperar clave'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
    dio.close();
  });
}
