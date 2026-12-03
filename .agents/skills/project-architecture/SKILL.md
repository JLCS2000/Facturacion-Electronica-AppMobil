---
name: project-architecture
description: "Diseñar o modificar carpetas, contratos entre módulos y componentes compartidos de FACe; usar al resolver decisiones de arquitectura o integración."
---

# Arquitectura e integración

## Fuentes
Leer [arquitectura](../../../docs/arquitectura.md), [modelo conceptual](../../../docs/modelo-dominio.md) y [flujo de colaboración](../../../CONTRIBUTING.md).

## Decisiones
- La organización es por funcionalidad: auth, clients, products, invoices, dashboard, profile y community. Crear capas data/domain/presentation cuando aporten separación real; no generar capas vacías para aparentar avance.
- Mantener configuración, red y errores compartidos en core; composición y navegación en app. No importar pantallas internas de otro módulo para reutilizar reglas de negocio.
- Antes de mover una clase, buscar sus consumidores y pruebas. Compartir solo contratos que realmente usan varios módulos.
- El modelo de dominio representa conceptos y propuestas; no documenta la base de datos interna del servidor. No crear esquema persistente, backend ni repositorios locales sin necesidad y alcance confirmados.
- Para emisiones y consultas de facturas, acordar DTO, precisión monetaria, paginación, cancelación y propiedad de estado antes de trabajar en paralelo.
- La autenticación tiene una base en una rama independiente: verificar su presencia antes de diseñar consumidores. Evitar duplicar el cliente HTTP cuando falte una capacidad.

## Resultado
Documentar el problema, la decisión y sus efectos sobre consumidores en la documentación existente. Actualizar enlaces al mover archivos. Verificar compilación y pruebas afectadas; una propuesta documentada no equivale a una integración terminada.
