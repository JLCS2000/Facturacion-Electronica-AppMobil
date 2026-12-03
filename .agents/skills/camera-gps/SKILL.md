---
name: camera-gps
description: "Integrar cámara, galería, foto de perfil, adjuntos y ubicación real en FACe, con permisos Android y manejo del ciclo de vida."
---

# Cámara, archivos y GPS

## Contexto
Leer [API](../../../docs/api.md), [plan de módulos](../../../docs/plan.md) y los manifiestos/configuración Android. Elegir plugins según dependencias actuales y consultar su documentación oficial vigente al implementarlos.

## Perfil y adjuntos — módulo VI, 2 puntos
- La rúbrica exige foto de perfil y una función adicional. El plan propone adjuntar foto a factura; nota de crédito o QR son alternativas, no requisitos acumulativos.
- Permitir cámara o galería y tratar cancelación como resultado normal. Mostrar vista previa y progreso sin duplicar subidas.
- Confirmar nombre del campo multipart, MIME, tamaños y categorías en Swagger. Extender la red compartida: su versión inicial solo maneja JSON.
- Reflejar la foto o adjunto que confirmó el servidor, no solo un archivo local como supuesto éxito.

## GPS — parte del módulo III
- Solicitar ubicación en el contexto de emisión. Manejar permiso inicial, denegado, denegación permanente, servicio desactivado y retorno desde ajustes.
- Usar coordenadas obtenidas del dispositivo. No asumir que el GPS puede verificarse con un test unitario ni usar una ubicación ficticia para la evaluación.
- Definir vigencia/precisión apropiadas sin inventar umbrales obligatorios de la API. Liberar listeners y atender el ciclo de vida.

## Validación Android
Solicitar únicamente permisos requeridos por el plugin y versión Android; galería no implica automáticamente acceso general al almacenamiento. Probar en teléfono cancelación, permisos denegados, cámara, galería, subida y GPS real. Mantener fotos y coordenadas privadas fuera de evidencias compartidas innecesarias.
