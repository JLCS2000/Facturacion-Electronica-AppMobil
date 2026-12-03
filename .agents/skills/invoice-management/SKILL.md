---
name: invoice-management
description: "Implementar o validar Mis facturas en FACe con paginación, detalle, PDF protegido, compartir y mapa de ubicaciones."
---

# Mis facturas — módulo IV, 3 puntos

## Contexto
Leer [API](../../../docs/api.md), [modelo](../../../docs/modelo-dominio.md) y `lib/features/invoices/README.md`. Confirmar filtros, paginación y respuesta PDF/compartir en Swagger.

## Implementación
- Paginar sin omitir ni duplicar facturas; conservar filtros al cargar más. No marcar que se cargó todo si solo se consultó una página.
- Mostrar partidas, importes y estado desde el detalle del servidor. No reconstruir una factura histórica con datos actuales del catálogo.
- El PDF es binario protegido: ampliar el transporte compartido para bytes cuando corresponda. No abrir directamente una URL protegida esperando que un navegador añada Authorization.
- Usar la respuesta documentada de compartir o un archivo temporal seguro según la implementación elegida. Nunca compartir token en el enlace; probar el acceso del destinatario.
- Gestionar archivos temporales, cancelación de descargas y errores de visor. No presentar una descarga fallida como PDF abierto.
- El mapa debe representar ubicaciones de facturas. Distinguir coordenadas ausentes de valores válidos como cero; no colocar un marcador falso.
- Definir cómo obtener todas las facturas que representará el mapa usando la paginación o filtros disponibles; indicar el alcance si muestra solo un subconjunto.
- Evaluar proveedor/mapa y configuración Android con el equipo antes de añadir dependencias o servicios externos.

## Validación
Probar al menos dos páginas, recarga, detalle, apertura del PDF en Android, compartir a otra app y correspondencia factura-marcador. Verificar las llamadas reales en bitácora.
