---
name: api-integration
description: "Integrar operaciones de la API REST oficial de FACe, incluidos DTO, autenticación, paginación, archivos y errores; usar cuando se añada o cambie una llamada HTTP."
---

# Integración de la API

## Contrato
Partir de [API del proyecto](../../../docs/api.md) y [autenticación](../../../docs/autenticacion.md). Consultar Swagger vigente antes de implementar método, ruta, query, cuerpo, formato de respuesta y errores. Si no está disponible, identificar qué contrato falta confirmar; avanzar en trabajo independiente sin inventar esquemas.

## Transporte compartido
- Base configurable en AppConfig. Antes de login usar la matrícula configurada; tras login usar token en Authorization, sin Bearer según el mandato.
- Inspeccionar `lib/core/network/api_client.dart` y `AuthController.authenticatedRequest`. `request` solo recibe cuerpos Map y devuelve JSON Map; `upload` envía un archivo multipart con progreso y cancelación (ver `docs/perfil.md`). Aún no hay queryParameters ni descarga de bytes.
- Extender ese contrato y sus consumidores con pruebas cuando el endpoint lo necesite. No enviar un PDF a un parser JSON ni un multipart como si fuera un mapa JSON.
- Aplicar DTO explícitos para solicitud/respuesta. No asumir que todos los listados comparten envoltura, nombres de página o tipos de id.
- Centralizar errores; un 401 autenticado invalida la sesión correspondiente, mientras que el 401 de login informa credenciales incorrectas. Evitar que una respuesta antigua elimine una sesión nueva.
- En 429 mostrar espera y respetar Retry-After o el campo documentado. No introducir reintentos globales que repitan emisiones, publicaciones o subidas.
- En búsquedas y paginación, controlar respuestas fuera de orden y duplicados. Liberar cancelaciones al salir cuando existan.

## Evidencia
Probar serialización y errores con respuestas simuladas sanitizadas; después realizar integración real dentro del alcance autorizado. Registrar operación, resultado y comprobación de bitácora sin cuerpos privados ni tokens. Los mocks no prueban el endpoint real.
