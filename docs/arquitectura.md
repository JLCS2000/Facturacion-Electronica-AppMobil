# Arquitectura de FACe

## Principios

Organización por funcionalidad y separación de responsabilidades. La base utiliza Flutter, Dio para HTTP y flutter_secure_storage para sesión; acordar dependencias adicionales mediante PR. La estructura es un contrato de equipo, no módulos funcionales terminados.

```text
lib/
  main.dart
  app/             # raíz, tema y navegación compartida
  core/            # config, red, errores, sesión y widgets comunes
  features/
    auth/ clients/ products/ invoices/ dashboard/ profile/ community/
      data/        # DTO, fuentes API, implementación del repositorio
      domain/      # entidades y contratos cuando aporten claridad
      presentation/ # pantallas, widgets y estado
```

Cada carpeta de módulo contiene un README de alcance; crear subcarpetas al implementar. Los módulos no deben depender de pantallas internas de otros módulos. Compartir modelos solo cuando haya un contrato estable. Cambios a rutas, errores, sesión o red requieren coordinación y revisión cruzada.

## Componentes visuales compartidos

El tema, tokens y widgets transversales viven fuera de `features/` para que todos los módulos los reutilicen:

- `lib/app/theme.dart`: paleta y temas globales de Material.
- `lib/core/widgets/app_button.dart`: botones compartidos.
- `lib/core/widgets/app_text_field.dart`: campos de formulario.
- `lib/core/widgets/app_card.dart`: tarjetas y contenedores.
- `lib/core/widgets/app_status_badge.dart`: etiquetas semánticas de estado.

Consultar [el sistema de diseño](design/DESIGN_SYSTEM.md) y [sus capturas](design/README.md) antes de crear una pantalla. Los widgets comunes no contienen lógica de negocio ni solicitudes de API.

## Integración prevista

Diseñar un único cliente HTTP que aplique URL y Authorization de forma centralizada; matrícula antes de la sesión, token tras login, almacenamiento seguro, eliminación al cerrar sesión o recibir 401 autenticado. Normalizar errores de red, validación y API; respetar `Retry-After` en 429. No repetir automáticamente operaciones de emisión. Ver `api.md` antes de implementar. El archivo `AppConfig` expone configuración; la base de autenticación incorpora cliente HTTP, controlador y almacenamiento seguro. Los demás módulos deben utilizar y extender los contratos compartidos mediante revisión.

Para facturas, mantener un `uid` estable por intento según Swagger; ante respuesta incierta comprobar el resultado antes de repetir. Polling con intervalo de 3 segundos, cancelable y que se detenga al finalizar o salir. Solicitar GPS real y manejar rechazo del permiso. No compartir credenciales entre integrantes; evitar datos de prueba sensibles en el repositorio.

## Calidad

Widgets con estados de carga, vacío y error. Validar formularios. Pruebas unitarias para reglas y cálculos, pruebas de widgets para flujos importantes y pruebas manuales controladas con API real. Ejecutar análisis y pruebas en cada PR. Los precios e impuestos requieren una estrategia de precisión decimal y reglas contrastadas con `/facturas/calcular`; no asumir redondeos.
