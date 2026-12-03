---
name: authentication
description: "Implementar, revisar o validar registro, login, recuperación, cambio de clave, persistencia y cierre de sesión en FACe."
---

# Cuenta y sesión — módulo I, 3 puntos

## Contexto
Leer [contrato de sesión](../../../docs/autenticacion.md), `lib/features/auth/`, `lib/core/config/app_config.dart` y [pruebas actuales](../../../test/auth_test.dart). Extender la base existente cuando esté presente; no recrearla.

## Invariantes
- Registro y login usan matrícula del capitán configurada, no matrícula demo ni token fijo.
- Tras login validar token, expiración y bandera de cambio obligatorio antes de aceptar la sesión. Persistir mediante SessionStore y almacenamiento seguro.
- Recuperación muestra la clave temporal porque lo exige el mandato. No guardarla ni registrarla en logs.
- Al iniciar con clave temporal, bloquear acceso a módulos hasta cambiarla. Mantener ese bloqueo al reiniciar; solo quitarlo tras confirmación y persistencia correctas.
- Distinguir cambio normal, que requiere clave actual según contrato, del cambio forzado.
- Al restaurar comprobar expiración y consultar sesión. No presentar una sesión local conservada durante una desconexión como verificación del servidor.
- Limpiar sesión en logout y 401 autenticado; un fallo remoto al cerrar no debe impedir limpiar el teléfono. No borrar una sesión nueva por una respuesta tardía de otra.
- Nunca exponer tokens en widgets, parámetros de enlaces o mensajes de error.

## Validación de aceptación
Cubrir registro, credenciales incorrectas, recuperación, cambio obligatorio, cambio normal, reapertura, expiración y cierre. Añadir pruebas de fallos de almacenamiento o concurrencia si se modifica esa lógica. Confirmar recorridos en Android y llamadas en bitácora antes de marcar el módulo verificado.
