---
name: community
description: "Implementar noticias, reproducción de videos y foro de preguntas/respuestas de FACe con la API del curso."
---

# Contenido y comunidad — módulo VII, 2 puntos

## Fuentes
Leer [API](../../../docs/api.md), sección comunidad del [modelo](../../../docs/modelo-dominio.md) y `lib/features/community/README.md`. Verificar autorización, paginación y formatos de contenido en Swagger.

## Alcance obligatorio
- Noticias: listado y detalle funcional. Usar el contenido del endpoint apropiado; no confundir una previsualización con el detalle.
- Videos: miniaturas y reproducción. Verificar el formato del enlace/código que entrega el curso y elegir una reproducción compatible con Android; comprobar que el usuario pueda reproducir, no solo ver la imagen.
- Foro: listado, detalle de pregunta con respuestas, publicación de pregunta y envío de respuesta. Actualizar el resultado tras confirmación y prevenir envíos repetidos mientras se procesa.
- Implementar carga, vacío, error y validaciones por operación. Si la respuesta falla, preservar el texto escrito y permitir reintento consciente.
- Resolver respuestas tardías al navegar o filtrar. Liberar reproductores y recursos al abandonar la pantalla.
- Si el contenido es HTML o lleva enlaces, elegir renderizado acorde al contrato sin habilitar permisos o JavaScript innecesarios.

## Validación
Probar noticia con detalle, miniatura faltante, reproducción real, consulta de foro y publicación/respuesta con datos de prueba autorizados. Comprobar resultados recargados y bitácora; un mock de reproductor no prueba reproducción en Android.
