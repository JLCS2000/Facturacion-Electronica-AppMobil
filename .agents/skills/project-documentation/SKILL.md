---
name: project-documentation
description: "Crear o mantener documentación técnica, estado, trazabilidad de rúbrica y desglose de tareas de FACe; usar para preparar trabajo del equipo o Jira."
---

# Documentación y planificación

## Fuentes actuales
Leer [AGENTS.md](../../../AGENTS.md), [README](../../../README.md), [plan](../../../docs/plan.md) y [backlog](../../../docs/backlog-jira.md) según alcance. Las rutas propuestas en AGENTS.md para architecture/api/development aún no sustituyen automáticamente los documentos planos existentes en docs.

## Trabajo
- Contrastar requisitos con mandato, contratos con Swagger y estado con código/pruebas. Marcar fecha, rama y evidencia; no inferir estado por el nombre de una carpeta o tarea.
- Mantener [PROJECT_STATUS](../../../docs/context/PROJECT_STATUS.md) para cambios relevantes. Diferenciar IN_REVIEW, IMPLEMENTED y VERIFIED según AGENTS.md; documentar integración pendiente.
- El modelo de clases no demuestra un esquema entidad-relación del servidor. Si se pide uno, aclarar qué almacenamiento se modela y representar solo contratos conocidos.
- Actualizar la fuente principal y enlazarla desde otros documentos; no copiar la misma explicación a cada skill. Mantener enlaces relativos y escribir en español.
- Para backlog, desglosar entregables verificables con requisito, aceptación, dependencia, responsable acordado y evidencia esperada. Separar tareas comunes de funcionalidades.
- Mantener responsables y fechas como propuestos si no están confirmados. Respetar que por ahora el usuario pidió distribuir tareas sin asignarlas en Jira.
- Una petición de lista o documentación no autoriza editar Jira, invitar personas, enviar mensajes ni publicar documentos externos. Utilizar conectores disponibles para acciones externas expresamente pedidas.

## Comprobación
Validar enlaces locales y consistencia entre estado, documentación y código. Informar contratos no confirmados sin presentar todo el proyecto como bloqueado. No ejecutar emisiones ni pruebas de app por cambios exclusivamente documentales.
