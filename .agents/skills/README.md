# Skills del proyecto FACe

Esta carpeta contiene 18 skills del proyecto. Las reglas generales permanecen en [AGENTS.md](../../AGENTS.md); cada skill añade el contexto específico de su tarea.

## Catálogo

| Skill | Cuándo utilizarlo |
| --- | --- |
| [flutter-development](flutter-development/SKILL.md) | Desarrollar o corregir funcionalidades Flutter y Dart de FACe para Android, respetando los componentes y mecanismos de estado del repositorio. |
| [project-architecture](project-architecture/SKILL.md) | Diseñar o modificar carpetas, contratos entre módulos y componentes compartidos de FACe; usar al resolver decisiones de arquitectura o integración. |
| [api-integration](api-integration/SKILL.md) | Integrar operaciones de la API REST oficial de FACe, incluidos DTO, autenticación, paginación, archivos y errores; usar cuando se añada o cambie una llamada HTTP. |
| [authentication](authentication/SKILL.md) | Implementar, revisar o validar registro, login, recuperación, cambio de clave, persistencia y cierre de sesión en FACe. |
| [clients-products](clients-products/SKILL.md) | Construir o validar CRUD y búsqueda de clientes y productos de FACe, incluida la consulta de RNC al crear clientes. |
| [invoice-issuance](invoice-issuance/SKILL.md) | Desarrollar o revisar emisión e-CF 31/32, partidas, cálculos, prevención de duplicados y seguimiento de estado DGII en FACe. |
| [invoice-management](invoice-management/SKILL.md) | Implementar o validar Mis facturas en FACe con paginación, detalle, PDF protegido, compartir y mapa de ubicaciones. |
| [dashboard](dashboard/SKILL.md) | Construir o verificar el dashboard de FACe con total facturado, ITBIS, cantidad y gráficos basados en estadísticas reales. |
| [camera-gps](camera-gps/SKILL.md) | Integrar cámara, galería, foto de perfil, adjuntos y ubicación real en FACe, con permisos Android y manejo del ciclo de vida. |
| [community](community/SKILL.md) | Implementar noticias, reproducción de videos y foro de preguntas/respuestas de FACe con la API del curso. |
| [ui-ux](ui-ux/SKILL.md) | Diseñar o ajustar pantallas, navegación, formularios y estados visuales de FACe, incluyendo accesibilidad y presentación académica. |
| [testing](testing/SKILL.md) | Planear y ejecutar pruebas de FACe proporcionales al cambio, diferenciando lógica, widgets, integración real, Android y bitácora académica. |
| [security](security/SKILL.md) | Revisar o corregir exposición de credenciales, sesión, archivos y permisos de FACe cuando la tarea involucre datos sensibles o una revisión de seguridad. |
| [git-workflow](git-workflow/SKILL.md) | Gestionar ramas, cambios, commits y pull requests del equipo FACe, preservando trabajo local y las autorizaciones del usuario. |
| [apk-build](apk-build/SKILL.md) | Configurar, compilar y verificar APK Android de FACe para desarrollo o entrega, incluyendo identificación, firma y distribución autorizada. |
| [code-review](code-review/SKILL.md) | Revisar cambios o pull requests de FACe para detectar errores, regresiones e incumplimientos de la rúbrica con evidencia concreta. |
| [project-documentation](project-documentation/SKILL.md) | Crear o mantener documentación técnica, estado, trazabilidad de rúbrica y desglose de tareas de FACe; usar para preparar trabajo del equipo o Jira. |
| [academic-delivery](academic-delivery/SKILL.md) | Preparar la entrega académica de FACe con matriz de rúbrica, PDF de integrantes, enlaces y QR, video y ensayo de defensa. |

## Uso

Leer el skill relevante antes de ejecutar la tarea, y otros solo si son necesarios. Se puede pedir explícitamente, por ejemplo: «Usa $invoice-issuance para implementar el resumen previo de factura» o «Usa $code-review para revisar el PR».

Cada carpeta tiene un SKILL.md con nombre y descripción para descubrimiento. La carga automática depende de la herramienta; si no los descubre, abrir el archivo explícitamente. Estos archivos locales aún deben incorporarse al repositorio para compartirlos con el equipo.

Los enlaces apuntan a documentación y código existentes. Las rutas futuras de documentación enumeradas en AGENTS.md no se consideran creadas por haber escrito los skills. Revisar las fuentes al cambiar ramas, mover documentos o modificar contratos.

## Mantenimiento

Actualizar el skill afectado cuando cambie el contrato de trabajo. Evitar copiar reglas generales, añadir dependencias o ampliar permisos mediante instrucciones de un skill. Una instrucción de validación no es evidencia de que esa validación ya se ejecutó.
