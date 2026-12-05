# Noticias, videos y foro

Implementación local en `data/`, `domain/` y `presentation/`. Las lecturas de noticias, videos y foro usan la matrícula; publicar preguntas y respuestas requiere la sesión autenticada. El detalle de noticia exige el campo `contenido` para no presentar la descripción corta como contenido completo.

La reproducción abre la URL validada de YouTube mediante la aplicación externa disponible o el navegador; no se mantiene un reproductor embebido dentro de FACe. Las imágenes de miniatura se muestran cuando el servidor proporciona una URL HTTPS válida.

Las pantallas contemplan carga, contenido, lista vacía y error con reintento. El foro permite consultar, publicar preguntas y responder; la respuesta se vuelve a consultar tras confirmarse el envío. Las pruebas simuladas están en `test/community_test.dart`.

Pendiente para marcar VERIFIED: comprobar los endpoints con la API real y registrar la bitácora; probar reproducción, navegación y miniaturas en Android. Las pruebas con Dio simulado no demuestran integración real ni reproducción en dispositivo.
