# Estado del proyecto FACe

Revisión documental: 4 de diciembre de 2026. Base: `feature/autenticacion-base`; foto de perfil preparada para la rama `feature/perfil-foto` (cambios aún no integrados). Este registro describe lo observado localmente; no acredita pruebas reales de la API ni instalación del APK.

| Área | Estado | Evidencia y pendiente |
| --- | --- | --- |
| Skills del proyecto | IMPLEMENTED | 18 archivos SKILL.md en [.agents/skills](../../.agents/skills/README.md). El validador quick_validate.py pasó para los 18; se comprobaron 68 enlaces locales del catálogo, skills y este registro. El uso en tareas reales se comprobará progresivamente. |
| Cuenta y sesión | IMPLEMENTED | Código en `lib/features/auth/` en esta rama. No implica integración en main ni verificación con cuenta real, bitácora o teléfono; consultar [autenticación](../autenticacion.md). |
| Clientes y productos | NOT_STARTED | Carpetas con README de alcance y pantallas pendientes. |
| Emisión | NOT_STARTED | Modelo y planificación disponibles; implementación pendiente. |
| Mis facturas y dashboard | NOT_STARTED | Carpetas con README de alcance y pantallas pendientes. |
| Perfil y comunidad | IN_PROGRESS | Foto de perfil (ítem 26) IMPLEMENTED en `lib/features/profile/`, ver [perfil](../perfil.md): cámara/galería, vista previa, subida con progreso, permisos y errores. Sin verificar: falta teléfono Android, API real y bitácora; contrato de MIME, tamaño y URL de la foto por confirmar en Swagger. Adjuntar foto a factura, noticias, videos y foro: NOT_STARTED. |
| Entrega académica | NOT_STARTED | Requisitos en [plan](../plan.md); aún falta preparar la entrega final. |

IMPLEMENTED significa que existe el trabajo; VERIFIED exige evidencia de los criterios aplicables. No convertir este inventario en una calificación académica. Antes de comenzar una tarea, revisar código y rama actuales y actualizar únicamente las áreas afectadas.
