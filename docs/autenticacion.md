# Contrato de cuenta y sesión

Fuente: [Swagger del curso](https://factura.ia3x.com/apix/docs) y [OpenAPI](https://factura.ia3x.com/apix/docs/openapi.yaml), consultados el 3 de diciembre de 2026. Base: `https://factura.ia3x.com/apix`. Verificar siempre el contrato vigente antes de integrar otros módulos.

| Operación | Ruta | Authorization | Solicitud | Respuesta y errores relevantes |
| --- | --- | --- | --- | --- |
| Registro | POST `/usuarios` | Matrícula | `correo`, `nombre`, `apellido`, `clave` (mínimo 6) | `usuario`; 409 si existe, 422 validación. |
| Iniciar | POST `/auth/login` | Matrícula | `correo`, `clave` | `token`, `expira`, `debe_cambiar_clave`, `usuario`; 401 credenciales incorrectas. |
| Recuperar | POST `/auth/reset` | Matrícula | `correo` | `clave_temporal`; 404 correo no registrado. La clave temporal dura una hora y es de un uso según Swagger. |
| Sesión actual | GET `/auth/me` | Token | Sin cuerpo | Datos del usuario; 401 sesión inválida. |
| Cambiar clave | POST `/auth/cambiar-clave` | Token | `nueva`; `actual` salvo sesión con clave temporal | Confirmación o error. |
| Cerrar | POST `/auth/logout` | Token | Sin cuerpo | Invalida el token en el servidor. |

Todas las llamadas usan `Authorization` sin prefijo según el mandato y Swagger; este formato se considera confirmado para el desarrollo. `CAPTAIN_ENROLLMENT` se pasa con `--dart-define`. No usar matrícula demo para evaluación. Al iniciar con clave temporal, se bloquea la navegación hasta cambiarla o cerrar sesión. El token, vencimiento e indicador de cambio se guardan en almacenamiento seguro. El servidor sigue siendo responsable de validar la sesión. Al reabrir, se comprueba vencimiento y se consulta `/auth/me`; ante desconexión se conserva el estado local y la siguiente operación puede volver a validar. Un 401 de una llamada autenticada borra la sesión; un 401 del login se muestra como error de acceso.

El cliente muestra los errores de la API y, ante 429, muestra el tiempo cuando el servidor lo informa, sin reintentos automáticos. No imprimir contraseñas, claves temporales, tokens ni cuerpos de autenticación en logs. La clave temporal se muestra al usuario por exigencia del curso y no se almacena.

## Archivos y uso

- `lib/core/network/`: transporte Dio y error común. Para futuras operaciones autenticadas, usar `AuthController.authenticatedRequest`, que añade el token y activa el manejo de 401; gestionar rutas públicas con matrícula según Swagger. Para subir archivos usar `AuthController.authenticatedUpload` (multipart con progreso y cancelación; ver [perfil](perfil.md)). No añadir reintentos automáticos para emisión ni subidas.
- `lib/features/auth/data/`: controlador de sesión y almacenamiento seguro.
- `lib/features/auth/presentation/`: acceso, registro, recuperación, cambio y control de navegación.
- Ejecutar `flutter run --dart-define=CAPTAIN_ENROLLMENT=MATRICULA_DEL_CAPITAN`. El valor incluido en el APK es extraíble: no usar esta configuración para secretos.
- `flutter analyze`, `flutter test` y `flutter build apk --debug`. Las pruebas usan respuestas simuladas: falta verificar registro, acceso, recuperación, cambio, cierre y bitácora con una cuenta real del curso en un dispositivo Android.

La base solo implementa cuenta y sesión; los demás módulos son marcadores. La firma definitiva del APK y el identificador Android siguen pendientes.
