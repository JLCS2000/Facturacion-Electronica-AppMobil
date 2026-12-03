---
name: flutter-development
description: "Desarrollar o corregir funcionalidades Flutter y Dart de FACe para Android, respetando los componentes y mecanismos de estado del repositorio."
---

# Desarrollo Flutter

## Contexto
Leer [arquitectura](../../../docs/arquitectura.md), [preparación](../../../README.md) y el README del módulo afectado. Confirmar la rama y las dependencias en pubspec antes de implementar: los skills describen prácticas y no garantizan que las clases citadas existan en todas las ramas.

## Implementación
- Ubicar las pantallas en `features/<modulo>/presentation` y separar acceso a datos y reglas cuando lo requiera la funcionalidad. Las carpetas de módulos pendientes son contratos de trabajo, no implementaciones.
- Reutilizar `lib/app/theme.dart`, navegación de `lib/app/`, `lib/core/network/` y la sesión existente. Evitar reemplazar la gestión de estado por otra biblioteca para una tarea local.
- El estado de autenticación actual usa ChangeNotifier. Mantener consistencia sin imponerlo a todo el proyecto si el equipo acuerda otro contrato.
- Crear DTO con tipos y nulabilidad derivados de Swagger; no convertir los tipos conceptuales Decimal o Date del diagrama directamente en clases Dart supuestamente disponibles.
- Comprobar `mounted` tras operaciones asíncronas antes de usar contexto o setState. Liberar controladores, listeners, temporizadores y suscripciones.
- Presentar carga, vacío, resultado y error según corresponda; desactivar envíos duplicados y conservar entradas tras fallos recuperables.

## Validación
Formatear los Dart modificados; ejecutar análisis y pruebas de comportamiento relevantes. Probar en Android si cambian navegación, teclado, permisos o plugins. Remitir fallos de API al contrato antes de alterar la interfaz para ocultarlos.
