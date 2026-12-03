---
name: dashboard
description: "Construir o verificar el dashboard de FACe con total facturado, ITBIS, cantidad y gráficos basados en estadísticas reales."
---

# Dashboard — módulo V, 2 puntos

## Fuentes
Leer [API](../../../docs/api.md), sección Dashboard del [modelo](../../../docs/modelo-dominio.md) y `lib/features/dashboard/README.md`. Confirmar esquema, filtros y semántica de `/estadisticas`.

## Funcionalidad
- Mostrar total, ITBIS y cantidad para un rango claramente indicado; alimentar al menos un gráfico con datos de la API.
- Usar el resumen del servidor como referencia. No sumar únicamente las facturas de una página ni mezclar períodos entre tarjetas y gráfico.
- Confirmar cómo trata el servidor facturas rechazadas y otros estados antes de comparar cifras. No inventar reglas fiscales.
- Ordenar series por período y respetar zona/formato de fechas documentados. No transformar ausencia de datos en ventas ficticias.
- Separar error de respuesta, datos vacíos y totales de cero. Mantener unidades monetarias y etiquetas legibles.
- Reutilizar precisión monetaria y tema del proyecto. Elegir biblioteca de gráficos solo si aporta una necesidad concreta y es compatible con el stack.

## Validación
Probar serie vacía, un punto, varios períodos y cambio de filtros con respuestas fuera de orden. Comparar tarjetas y gráfico con la misma respuesta real del endpoint; comprobar bitácora.
