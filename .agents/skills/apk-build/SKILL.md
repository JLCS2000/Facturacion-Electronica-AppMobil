---
name: apk-build
description: "Configurar, compilar y verificar APK Android de FACe para desarrollo o entrega, incluyendo identificación, firma y distribución autorizada."
---

# Compilación y APK Android

## Contexto
Leer [preparación](../../../README.md), [plan de entrega](../../../docs/plan.md), `android/app/build.gradle.kts`, manifiestos, pubspec y [CI](../../../.github/workflows/flutter.yml). Inspeccionar configuración real antes de asumir versión de Flutter, JDK o firma.

## Preparación y build
- Ejecutar `flutter doctor` si hay problemas de entorno y diagnosticar el error concreto. No actualizar todo el toolchain para corregir un fallo local sin evidencia.
- Configurar el formato de matrícula del capitán documentado en `docs/api.md`; se pasa con `--dart-define=CAPTAIN_ENROLLMENT=VALOR`. No usar el texto de ejemplo como valor real.
- Construir con `flutter build apk --debug` para desarrollo o `flutter build apk --release` para entrega, añadiendo la configuración confirmada.
- Revisar applicationId, namespace, versión, icono y permisos. El punto de partida usa identificador provisional y release firmado con configuración debug: no describirlo como firma final.
- Configurar firma solo dentro del alcance solicitado y mantener almacén/contraseñas fuera de Git. No generar ni sustituir una clave existente sin comprobar su uso.
- Identificar el APK resultante y revisión de código. Evitar subir binarios al historial; distribuir mediante artifacts o mecanismo autorizado.

## Aceptación
Instalar y abrir en un teléfono distinto al de desarrollo; probar API, permisos y recorridos centrales. Comprobar descarga pública sin sesión del propietario antes de entrega. Compilar no equivale a instalar ni a verificar módulos.

Para PDF, video, QR y defensa cargar [academic-delivery](../academic-delivery/SKILL.md) cuando esa sea la tarea.
