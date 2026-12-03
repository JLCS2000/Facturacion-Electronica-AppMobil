# Sistema de diseño FACe

## Propósito

FACe usa el prototipo móvil aprobado en Google Stitch como referencia visual. Este documento traduce sus decisiones a reglas que pueden aplicar todos los integrantes y sus asistentes de IA. La implementación central de los colores está en `lib/app/theme.dart`; las pantallas deben consumir el tema y los componentes compartidos, no definir una identidad visual independiente.

## Identidad y composición

- Aplicación móvil Android, con interfaz en español.
- Superficies claras, tarjetas blancas y fondo casi blanco.
- Azul marino para la identidad y las acciones principales.
- Verde azulado para acciones positivas y elementos de navegación destacados.
- El marrón oscuro es un color terciario de apoyo; reservarlo para usos puntuales.
- Bordes redondeados, divisores sutiles y sombras ligeras.
- Diseño compacto, pero con texto legible y áreas táctiles cómodas.
- Mostrar importes en RD$ y mantener los términos dominicanos e-CF, NCF, RNC, ITBIS y DGII.

## Tokens de color

Los valores siguientes se transcribieron de la lámina de tokens que el equipo compartió desde Stitch. La captura `design-system.png` debe agregarse para que todos puedan cotejarlos directamente.

| Token | Valor | Uso |
|---|---|---|
| Primary | `#002852` | Acciones principales, encabezados y navegación seleccionada |
| Primary container | `#103B73` | Contenedores y énfasis secundarios de la identidad |
| Secondary | `#006A61` | Acción positiva, como emitir factura |
| Secondary container | `#D2F5F0` | Fondo suave para elementos secundarios |
| Tertiary | `#421800` | Acento terciario ocasional |
| Tertiary container | `#FFDCCB` | Fondo suave asociado al acento terciario |
| Surface | `#F9F9FE` | Fondo general de pantallas |
| Surface container | `#EEEFF3` | Superficies agrupadas y controles discretos |
| Surface bright | `#FFFFFF` | Tarjetas y campos sobre el fondo |
| Outline | `#737781` | Bordes y divisores con contraste suficiente |
| Success | `#15803D` | Aceptado o completado |
| Warning | `#B45309` | En proceso o advertencia |
| Error | `#BA1A1A` | Rechazo, error o validación fallida |

Usar los colores de estado junto a texto o iconografía; nunca comunicar un estado solo mediante color. No alterar la paleta localmente. Si una captura posterior revela una discrepancia, actualizar este documento y `lib/app/theme.dart` en el mismo cambio.

## Tipografía

La lámina de Stitch muestra Mulish para encabezados, Instrument Sans para texto y Source Code Pro para contenido monoespaciado. Mantener una jerarquía clara entre título de pantalla, título de sección, texto normal, texto auxiliar y etiquetas. Los textos de ayuda y etiquetas deben seguir siendo legibles en teléfono.

El proyecto todavía no confirma que esas familias estén empaquetadas como recursos Flutter. Hasta incorporar los archivos de fuente al repositorio, utilizar la fuente sans serif disponible del sistema y no declarar dependencias de fuente externas sin agregarlas y verificarlas correctamente.

## Componentes y comportamiento

- **Botón principal:** azul marino, texto de alto contraste, forma redondeada; usar verde azulado para la acción positiva destacada cuando corresponda.
- **Campos:** etiqueta visible, borde sutil, ayuda o error junto al campo; conservar los valores si una operación falla.
- **Tarjetas:** fondo blanco, borde o sombra discretos, contenido agrupado y jerarquía tipográfica clara.
- **Chips y estados:** etiquetas breves para filtros y estados de factura; combinar color, texto e icono cuando aplique.
- **Navegación:** mantener consistentes las secciones Inicio, Facturas, Clientes, Productos y Más en las pantallas principales.
- **Listas:** búsqueda y filtros claramente distinguibles; representar explícitamente carga, error y ausencia de resultados.
- **Formularios:** mostrar validación junto al campo, conservar entrada ante errores y facilitar navegación con teclado.
- **Factura:** diferenciar aceptada, en proceso, rechazada y resultado incierto; no prometer aceptación por DGII.
- **Permisos:** explicar para qué se necesita cámara o ubicación y ofrecer una salida recuperable si se deniegan.

### Widgets Flutter compartidos

Para evitar que cada módulo vuelva a resolver los mismos controles, reutilizar estos widgets cuando correspondan:

- `AppButton` (`lib/core/widgets/app_button.dart`): acción primaria/secundaria, icono opcional y estado ocupado.
- `AppTextField` (`lib/core/widgets/app_text_field.dart`): campo de formulario con etiqueta, validación, teclado y adornos opcionales.
- `AppCard` (`lib/core/widgets/app_card.dart`): contenedor de contenido con forma y espaciado consistente.
- `AppStatusBadge` (`lib/core/widgets/app_status_badge.dart`): etiqueta de estado con tono semántico; acompañar siempre el color con texto.

Los widgets son una base común, no una obligación para todo caso. Extenderlos de manera compatible cuando aparezca una necesidad repetida; evitar duplicar variantes casi iguales en cada feature.

## Estados mínimos

Cada operación debe diseñarse con los estados que correspondan:

- Carga.
- Contenido disponible.
- Lista o resultado vacío.
- Error recuperable con una acción clara cuando sea posible.
- Validación de formulario.
- Éxito o confirmación.
- Sin conexión cuando la operación dependa de red.

## Referencias visuales

Consultar el [índice y mapa de capturas](README.md#mapa-de-capturas). Las capturas del prototipo deben residir en `docs/design/screenshots/`, versionadas en Git. El prototipo web sirve como fuente editable, mientras que las capturas y este documento permiten trabajar sin acceder a Stitch.

## Al actualizar el diseño

1. Actualizar el prototipo de Stitch según la decisión del equipo.
2. Reemplazar o agregar capturas en `docs/design/screenshots/`.
3. Actualizar este documento si cambian tokens, tipografía o patrones.
4. Sincronizar los tokens del tema Flutter en `lib/app/theme.dart`.
5. Revisar las pantallas afectadas antes de integrar el cambio.
