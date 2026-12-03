---
name: ui-ux
description: "Diseñar o ajustar pantallas, navegación, formularios y estados visuales de FACe, incluyendo accesibilidad y presentación académica."
---

# Interfaz y experiencia — módulo VIII

## Contexto
Leer primero [índice de diseño](../../../docs/design/README.md), [sistema de diseño](../../../docs/design/DESIGN_SYSTEM.md), [tema Flutter](../../../lib/app/theme.dart), [navegación actual](../../../lib/app/home_page.dart) y [plan](../../../docs/plan.md). Revisar la captura relacionada dentro de `docs/design/screenshots/` si está disponible. Inspeccionar la pantalla afectada antes de cambiar componentes globales. Si la IA no puede interpretar imágenes, seguir los tokens y reglas escritos, sin suponer detalles no documentados.

## Componentes compartidos
- Reutilizar `AppButton`, `AppTextField`, `AppCard` y `AppStatusBadge` desde `lib/core/widgets/` cuando encajen con el caso. Mantener la lógica de negocio en el feature y los tokens globales en `lib/app/theme.dart`.

## Criterios de diseño
- Mantener identidad FACe, mensajes en español y consistencia de colores, tipografía, espaciado y controles.
- Diseñar carga, contenido, vacío y error según operación. Conservar campos ante fallos y dar una acción recuperable cuando exista.
- Validar cerca del campo correspondiente. Mostrar importes y fechas con formato acordado sin alterar su valor para enviar al servidor.
- Mantener selección, navegación atrás y teclado coherentes; el cambio de clave forzado no permite acceder al resto de módulos.
- Adaptar formularios a pantallas pequeñas, teclado abierto y texto ampliado. Asegurar contraste, etiquetas accesibles y objetivos táctiles suficientes; no comunicar estado solo por color.
- Mostrar diferencias entre comprobante en proceso, aceptado, rechazado y resultado incierto sin prometer aceptación.
- El icono final incluye rostros o avatares de los cinco. El tema o una pantalla bonita no cubren por sí solos toda la calidad de la rúbrica.
- Crear componentes compartidos cuando exista reutilización real; evitar imponer una biblioteca visual nueva para cambios locales.

## Verificación
Revisar visualmente estados y navegación en Android, con teclado y texto ampliado cuando aplique. Complementar con pruebas de widgets para comportamiento importante; no usar capturas simuladas como evidencia funcional.
