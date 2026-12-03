---
name: code-review
description: "Revisar cambios o pull requests de FACe para detectar errores, regresiones e incumplimientos de la rúbrica con evidencia concreta."
---

# Revisión de código

## Contexto
Leer [arquitectura](../../../docs/arquitectura.md), [reglas de PR](../../../CONTRIBUTING.md) y documentación del módulo. Identificar base y alcance del diff, incluidos archivos nuevos y cambios aún no fusionados.

## Revisión
- Seguir el flujo completo: widget, estado, DTO, transporte, sesión y resultado. Comparar con criterio de rúbrica y Swagger cuando cambie una operación.
- Buscar errores de comportamiento antes que preferencias de estilo: doble emisión, totales incorrectos, sesión inválida conservada, respuesta tardía, paginación incompleta, PDF procesado como JSON o permisos mal resueltos.
- Verificar que pruebas cubran el riesgo introducido y que no se presenten mocks como evidencia real.
- Revisar secretos, manejo de fallos y recursos que quedan activos tras salir. No exigir una migración arquitectónica para aceptar una solución compatible.
- Formular cada hallazgo con ubicación concreta, condición que lo dispara, efecto y prioridad. Distinguir fallo comprobado de pregunta o incertidumbre.
- No modificar el PR, aprobar como otra persona ni fusionarlo salvo que la solicitud autorice esa acción. Una revisión no concede autorización para merge.

## Resultado
Presentar primero hallazgos accionables ordenados por impacto, luego validaciones y dudas que afectan la aceptación. Si no hay hallazgos, decirlo e indicar los límites de las comprobaciones. No inventar problemas para llenar la revisión.
