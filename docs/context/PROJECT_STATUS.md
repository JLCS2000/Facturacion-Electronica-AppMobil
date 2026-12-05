# Estado del proyecto FACe

Revisión: 5 de diciembre de 2026. Rama local: `feature/lenin-perfil-foto`. Este registro describe código y pruebas locales; no acredita integración real con la API ni instalación del APK.

| Área | Estado | Evidencia y pendiente |
| --- | --- | --- |
| Skills del proyecto | IMPLEMENTED | 18 archivos SKILL.md en [.agents/skills](../../.agents/skills/README.md). El validador quick_validate.py pasó para los 18; se comprobaron 68 enlaces locales del catálogo, skills y este registro. El uso en tareas reales se comprobará progresivamente. |
| Cuenta y sesión | IMPLEMENTED | Código en `lib/features/auth/` en esta rama. No implica integración en main ni verificación con cuenta real, bitácora o teléfono; consultar [autenticación](../autenticacion.md). |
| Clientes y productos | NOT_STARTED | Carpetas con README de alcance y pantallas pendientes. |
| Emisión | NOT_STARTED | Modelo y planificación disponibles; implementación pendiente. |
| Mis facturas y dashboard | IN_PROGRESS | SCRUM-31 tiene una pantalla local de adjuntos fotográficos ligada a cada ID de factura; no hay detalle, PDF, compartir ni mapa. Mis facturas y dashboard siguen incompletos. |
| Perfil y comunidad | IN_PROGRESS | Foto de perfil, adjuntar foto a factura (SCRUM-31), noticias (SCRUM-32), videos (SCRUM-33) y foro (SCRUM-34/35) tienen implementación local y pruebas simuladas. Revisar [perfil](../perfil.md), [facturas](../../lib/features/invoices/README.md) y [comunidad](../../lib/features/community/README.md). No marcar VERIFIED: falta integración real, bitácora y verificación Android. La reproducción de video abre un cliente externo. |
| Entrega académica | NOT_STARTED | Requisitos en [plan](../plan.md); aún falta preparar la entrega final. |

IMPLEMENTED significa que existe el trabajo; VERIFIED exige evidencia de los criterios aplicables. No convertir este inventario en una calificación académica. Antes de comenzar una tarea, revisar código y rama actuales y actualizar únicamente las áreas afectadas.
