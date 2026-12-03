# API del curso y Swagger

- Base: https://factura.ia3x.com/apix
- Swagger interactivo: https://factura.ia3x.com/apix/docs
- Contrato OpenAPI oficial: https://factura.ia3x.com/apix/docs/openapi.yaml
- Lectura consultada: 3 de diciembre de 2026, versión declarada 1.5.0. El servidor es la fuente de verdad: comprobar el contrato vigente antes de cada implementación.

Swagger permite revisar esquemas, parámetros y respuestas y usar Authorize con matrícula o token. Probar operaciones de lectura primero; emitir produce comprobantes reales en TesteCF sin validez fiscal. No usar credenciales o datos sensibles en ejemplos compartidos. El mandato solicita enviar Authorization sin prefijo Bearer; después del login el token sustituye la matrícula. Confirmar con el profesor el formato correcto de la matrícula antes de probar.

## Mapa de endpoints

| Módulo | Operaciones principales |
| --- | --- |
| Acceso | POST `/usuarios`, `/auth/login`, `/auth/reset`, `/auth/cambiar-clave`, `/auth/logout`; GET `/auth/me` |
| Clientes | GET/POST `/clientes`; GET/PUT/DELETE `/clientes/{id}`; GET `/rnc/{rnc}` |
| Productos | GET/POST `/productos`; GET/PUT/DELETE `/productos/{id}` |
| Emisión | POST `/facturas/calcular` y `/facturas`; GET `/facturas/{id}/estado` |
| Facturas | GET `/facturas`, `/facturas/{id}`, `/facturas/{id}/pdf`; POST `/facturas/{id}/compartir` |
| Dashboard | GET `/estadisticas` |
| Perfil y adjuntos | POST/DELETE `/auth/me/foto`; GET/POST `/facturas/{id}/adjuntos` |
| Comunidad | GET `/noticias`, `/noticias/{id}`, `/videos`, `/foro/preguntas`, `/foro/preguntas/{id}`; POST `/foro/preguntas`, `/foro/preguntas/{id}/respuestas` |
| Catálogos | GET `/catalogos`, `/catalogos/{nombre}` |

Consultar en Swagger los cuerpos, códigos, tipos, paginación y requisitos concretos. `FacturaNueva` exige `tipo_ecf`, `items`, `latitud` y `longitud`; existen condiciones específicas de receptor. El campo opcional `uid` ayuda a evitar duplicados al reintentar. El endpoint de cálculo debe utilizarse para contrastar el resumen previo.

## Errores y límites

Respuestas JSON con `ok`; errores con `error` y `codigo`. Ante 401 en una petición autenticada, borrar sesión y volver a login. Para 429 mostrar el error y respetar `Retry-After` o `reintentar_en`, sin bucles. Límites indicados: emisiones 10/min y 200/día; registro, recuperación y login 20/min; consulta RNC 20/min; subida de archivos 20/min; otras llamadas 120/min. Polling de estado cada 3 segundos hasta `es_final`, cancelable al salir. Revisar Swagger por cambios.

La base de autenticación está implementada y pendiente de validación con la API real; los demás módulos aún están pendientes. No confundir documentación del servicio externo con un servidor Swagger propio: no se desarrolla backend adicional para este proyecto.
