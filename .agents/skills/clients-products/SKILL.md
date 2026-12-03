---
name: clients-products
description: "Construir o validar CRUD y búsqueda de clientes y productos de FACe, incluida la consulta de RNC al crear clientes."
---

# Clientes y productos — módulo II, 3 puntos

## Contexto
Leer [API](../../../docs/api.md), [modelo](../../../docs/modelo-dominio.md) y los README de `lib/features/clients/` y `lib/features/products/`. Confirmar esquemas de clientes, productos y consulta RNC en Swagger.

## Funcionalidad
- Implementar para ambos catálogos listado con búsqueda, creación, edición y eliminación. Mostrar carga, lista vacía y fallo recuperable.
- Consultar RNC a través del endpoint del curso al crear cliente; mostrar resultado y permitir resolver errores de consulta sin sustituirlos por datos inventados.
- Conservar RNC y códigos como texto. Aplicar formatos y obligatoriedad del contrato; no inferir validaciones fiscales a partir de ejemplos.
- Validar precio, nombre, cantidad de caracteres y tasas permitidas según Swagger. Respetar la representación monetaria acordada; no introducir otra para este módulo.
- Confirmar la eliminación y actualizar el listado solo tras respuesta o con reversión explícita si se usa actualización optimista.
- Coordinar selectores con emisión: entregar datos por contrato/modelo estable, sin acoplar a su pantalla. No asumir que modificar un catálogo cambia facturas ya emitidas.
- Implementar paginación si el endpoint la requiere; impedir que una búsqueda antigua sobrescriba los resultados nuevos.

## Validación
Probar alta, búsqueda, cambio y eliminación, RNC sin resultado, validación rechazada y fallo de red. Comprobar que los datos reaparecen al recargar y que las llamadas reales quedan en bitácora.
