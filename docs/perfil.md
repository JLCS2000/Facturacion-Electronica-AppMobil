# Foto de perfil (módulo VI — ítem 26 del backlog)

Responsable propuesto: Lenin Vladimir (por confirmar por el equipo).
Criterio de aceptación: tomar o elegir imagen, subirla y mostrar el resultado; manejar permisos y errores.

Estado: **IMPLEMENTED**, sin verificar. La implementación local usa la API confirmada en OpenAPI 1.5.0; falta probarla en un teléfono Android con la API real y revisar la bitácora. Hasta entonces no debe marcarse VERIFIED.

## Contrato usado

| Operación | Ruta | Authorization | Solicitud | Fuente |
| --- | --- | --- | --- | --- |
| Consultar perfil | GET `/auth/me` | Token, sin Bearer | Sin cuerpo | [autenticación](autenticacion.md) |
| Subir foto | POST `/auth/me/foto` | Token, sin Bearer | `multipart/form-data` con el campo `foto`; JPEG, PNG o WebP; máximo 6 MB | OpenAPI 1.5.0 |

Swagger 1.5.0 confirma que `GET /auth/me` y la respuesta de subida incluyen `foto_url`; si la subida no devuelve la URL utilizable, la app vuelve a consultar `/auth/me`. El servidor reduce la imagen a 512 px y elimina EXIF/GPS. La implementación cliente también limita la resolución de selección para reducir la transferencia.

La API documenta `foto_url` como pública y sin header; si es relativa, se resuelve contra la base de la API. La app no envía el token al solicitar la imagen. No hay reintentos automáticos. Límite de subida indicado por el servicio: 20/min (ver [API](api.md)).

## Flujo

1. Inicio → **Perfil y comunidad** → **Cambiar foto**.
2. Hoja con **Tomar foto** o **Elegir de la galería**, cada una con su motivo.
3. Si el usuario cancela la cámara o la galería, no pasa nada: no hay error ni aviso.
4. **Vista previa** con *Cancelar* / *Subir foto*.
5. Subida con avance en porcentaje y *Cancelar subida*. Mientras hay una operación en curso el botón queda deshabilitado y el controlador ignora una segunda subida (sin duplicados).
6. Al terminar se muestra la foto que **confirma el servidor** (no la local) y un aviso de éxito. La imagen local solo es vista previa durante la subida.
7. La copia temporal de la imagen se elimina al terminar, con éxito o error.

Estados cubiertos: carga del perfil, perfil sin foto, subiendo, éxito, error recuperable, error de carga con *Reintentar*, aviso cuando el servidor no informa la foto.

## Permisos

`image_picker` abre la **cámara del sistema** y el **selector de fotos del sistema**; por eso el manifiesto **no** declara `CAMERA` ni permisos de almacenamiento (regla de la skill `camera-gps`: solo lo que el plugin requiere). Se añadió únicamente `<queries>` para `IMAGE_CAPTURE` (visibilidad de la app de cámara en Android 11+), que no es un permiso.

Aun así se manejan: permiso de cámara o fotos denegado (diálogo que explica para qué se usa y ofrece la otra fuente), cámara no disponible, formato no compatible y error desconocido. Si un plugin futuro declara `CAMERA`, la denegación ya tiene ruta recuperable. No se agregó `permission_handler` para abrir Ajustes: el diálogo indica la ruta manual.

Android puede destruir la actividad mientras se usa la cámara; al abrir el perfil se intenta recuperar la foto pendiente (`retrieveLostData`).

## Decisiones

- La imagen se reduce a 512 px al elegirla; el servidor también normaliza la imagen y elimina metadatos EXIF/GPS.
- Se extendió la red compartida con `ApiClient.upload` (multipart, progreso, cancelación) y `AuthController.authenticatedUpload`. Las fotos devueltas por la API son públicas y se solicitan sin token. `request` conserva su comportamiento; `enrollmentRequest` atiende lecturas que requieren matrícula.
- Un 401 durante la subida limpia la sesión y la pantalla vuelve al acceso.
- Se agregó la dependencia `image_picker`. Ejecutar `flutter pub get` y **versionar el `pubspec.lock` actualizado**.
- Fuera de alcance: quitar foto (`DELETE /auth/me/foto`) y adjuntar foto a factura (ítem 27, comparte el mismo selector y la subida).

## Archivos

```text
lib/features/profile/
  domain/  user_profile.dart, picked_photo.dart
  data/    photo_picker.dart, profile_controller.dart
  presentation/ profile_page.dart, profile_avatar.dart
test/profile_test.dart
```

## Pruebas automáticas (simuladas)

`test/profile_test.dart` comprueba, con API simulada: análisis del perfil, MIME por extensión, multipart con campo `foto` y `Authorization` sin Bearer, foto confirmada por el servidor, consulta de respaldo a `/auth/me`, subida única, 413/415/422/429/401, cancelación, archivo ilegible, permiso denegado, y los flujos de pantalla (cancelar, permiso, vista previa, formato no compatible). **No prueban que el endpoint real funcione.**

## Prueba manual en Android (pendiente)

Registrar resultado y bitácora, sin capturas con datos privados:

- [ ] Tomar foto y subirla; se ve la foto del servidor tras el aviso de éxito.
- [ ] Elegir de la galería y subirla.
- [ ] Cancelar en la cámara, en la galería, en la vista previa y durante la subida.
- [ ] Reabrir la app y confirmar que la foto persiste (viene del servidor).
- [ ] Pulsar *Cambiar foto* varias veces seguidas: una sola subida en la bitácora.
- [ ] Modo avión durante la subida: error comprensible y sin sesión cerrada.
- [ ] Imagen muy grande y formato no JPG/PNG: mensaje claro.
- [ ] Rotar la pantalla y matar la app con la cámara abierta.
- [ ] Confirmar tipos MIME, tamaño y campo de URL en Swagger y actualizar este documento.
