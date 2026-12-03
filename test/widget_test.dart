import 'package:face_app/app/face_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('abre un módulo y permite regresar al inicio', (tester) async {
    await tester.pumpWidget(const FaceApp());
    expect(find.text('Facturación electrónica'), findsOneWidget);
    await tester.tap(find.text('Clientes'));
    await tester.pumpAndSettle();
    expect(find.text('Módulo pendiente de implementación.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Facturación electrónica'), findsOneWidget);
  });
}
