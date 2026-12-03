---
name: invoice-issuance
description: "Desarrollar o revisar emisión e-CF 31/32, partidas, cálculos, prevención de duplicados y seguimiento de estado DGII en FACe."
---

# Emisión — módulo III, 4 puntos

## Fuentes
Leer [modelo y solicitud de factura](../../../docs/modelo-dominio.md), [API](../../../docs/api.md) y el contrato Swagger vigente de cálculo, emisión y estado. Usar ubicación real y las reglas de receptor propias de cada tipo.

## Flujo
- Separar borrador/solicitud, resumen calculado, factura emitida y respuesta de estado. No exigir NCF ni id del servidor antes de emitir.
- Permitir seleccionar cliente, agregar/quitar partidas y modificar cantidades. Verificar receptor para 31 y reglas de 32 en el contrato; no asumir obligatoriedad idéntica.
- Elegir con el equipo precisión y redondeo. Decimal en el diagrama es conceptual. Contrastar subtotal, ITBIS, descuentos y total con `/facturas/calcular`; invalidar el resumen si cambian las partidas.
- Obtener GPS real con permisos y servicio disponibles; no sustituir fallo por coordenadas de ejemplo.
- Mantener uid estable para el mismo intento conforme al contrato. Desactivar el botón durante envío y preservar el contexto del intento.
- Si hay timeout después del envío, el resultado es incierto. No reemitir automáticamente ni generar un uid nuevo para ocultar la incertidumbre; reconciliar usando operaciones realmente disponibles en la API. Si no existe una consulta apropiada, informar la limitación.
- Mostrar respuesta DGII y consultar estado hasta la bandera final documentada. La guía actual indica 3 segundos: confirmar vigencia, evitar consultas simultáneas, cancelar al salir y respetar 429.
- Final no equivale necesariamente a aceptada: presentar rechazo y mensaje del servicio.

## Validación
Probar cálculos y cambios de partidas con casos de redondeo; simular doble toque, timeout y estados finales. Las emisiones reales en TesteCF se hacen de forma controlada dentro del alcance autorizado, sin bucles; verificar respuesta y bitácora.
