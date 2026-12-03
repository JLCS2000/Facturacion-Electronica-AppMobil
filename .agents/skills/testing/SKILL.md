---
name: testing
description: "Planear y ejecutar pruebas de FACe proporcionales al cambio, diferenciando lógica, widgets, integración real, Android y bitácora académica."
---

# Pruebas y evidencia

## Preparación
Leer [plan de aceptación](../../../docs/plan.md), [CI](../../../.github/workflows/flutter.yml) y las pruebas relacionadas en `test/`. Elegir comprobaciones por riesgo; no repetir una batería ya aprobada si no cambió el código ni queda una duda relevante.

## Niveles
- Unidad: reglas de totales y redondeo, DTO, paginación, sesión y manejo de errores. Usar valores que revelen diferencias reales; evitar pruebas que solo repliquen la implementación.
- Widget: validaciones, carga/error, bloqueo por clave temporal, doble envío y navegación importante.
- Integración API: operaciones autorizadas con datos mínimos, resultado comprobable y bitácora cuando aplique. Usar mocks para timeout/429 antes de provocar límites reales.
- Android físico: permisos, cámara, GPS, reproducción, PDF, compartir y APK instalado. Un build exitoso no demuestra estos comportamientos.

## Comandos
Desde la raíz, según el cambio:
```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```
No modificar dependencias ni compilar APK solo por una corrección documental. Para cambios Dart, formatear los archivos afectados antes de comprobar el formato.

## Registro
Informar comando, resultado, rama/revisión y limitación; no marcar VERIFIED con mocks cuando el criterio exige API/bitácora o dispositivo. Para emisión usar simulaciones y pocas pruebas controladas en TesteCF; nunca bucles para generar datos.
