# AGENTS.md

## 1. Project Identity

- **Project:** Facturación Electrónica App Móvil.
- **Framework:** Flutter.
- **Language:** Dart.
- **Target:** Android.
- **Team:** Five developers.
- **Repository:** https://github.com/enmanuel0112/Facturacion-Electronica-AppMobil
- **Backend:** API REST oficial del curso.
- **Environment:** TesteCF.
- **Task Management:** Jira.
- **Documentation Language:** Spanish.

Este proyecto es una aplicación móvil académica para gestionar clientes, productos y facturación electrónica, utilizando la API proporcionada por el profesor.

El objetivo principal es completar los 20 puntos obligatorios de la rúbrica mediante funcionalidades reales, verificables y correctamente integradas.

## 2. Mission

Todo agente que trabaje en este repositorio debe contribuir al desarrollo de una aplicación:

- Funcional.
- Segura.
- Mantenible.
- Consistente.
- Fácil de utilizar.
- Compatible con Android.
- Correctamente integrada con la API oficial.
- Preparada para evaluación y defensa académica.

Priorizar funcionalidad, calidad y simplicidad sobre complejidad arquitectónica innecesaria.

## 3. Mandatory Rules

Estas reglas aplican a todas las tareas:

1. Inspeccionar el código antes de modificarlo.
2. Respetar la arquitectura existente.
3. Consultar la documentación relacionada con la tarea.
4. Utilizar los skills correspondientes.
5. No inventar contratos de API.
6. No introducir credenciales en el repositorio.
7. No modificar módulos ajenos sin justificación.
8. No revertir cambios de otros integrantes.
9. No realizar cambios destructivos sin autorización.
10. No agregar dependencias innecesarias.
11. No crear un backend propio.
12. No utilizar Docker ni Kubernetes.
13. Ejecutar las validaciones correspondientes.
14. Actualizar la documentación afectada.
15. Reportar errores y limitaciones.
16. No afirmar que una funcionalidad está verificada sin evidencia.

## 4. Source of Truth

Utilizar las siguientes fuentes según el tipo de información:

| Información | Fuente principal |
|---|---|
| Reglas para agentes | AGENTS.md |
| Requisitos académicos | Mandato y rúbrica oficial |
| Contratos API | Swagger oficial |
| Implementación actual | Código fuente |
| Dependencias | pubspec.yaml y pubspec.lock |
| Arquitectura | Código y documentación arquitectónica |
| Estado del proyecto | Código, pruebas y PROJECT_STATUS.md |
| Responsabilidades | TEAM.md y asignaciones confirmadas |
| Tareas | Jira y pull requests |

Si existen contradicciones entre documentación, código y requisitos oficiales, identificarlas antes de realizar modificaciones.

Nunca resolver una contradicción inventando información.

## 5. Context Loading

Antes de implementar una tarea, consultar únicamente el contexto necesario.

### Contexto general

- `docs/context/PROJECT.md`
- `docs/context/REQUIREMENTS.md`
- `docs/context/RUBRIC.md`
- `docs/context/PROJECT_STATUS.md`
- `docs/context/TEAM.md`

### Arquitectura

- `docs/architecture/ARCHITECTURE.md`
- `docs/architecture/DATA_FLOW.md`
- `docs/architecture/DOMAIN_MODEL.md`
- `docs/architecture/DECISIONS.md`

### API

- `docs/api/API_GUIDE.md`
- `docs/api/ENDPOINTS.md`
- `docs/api/AUTHENTICATION.md`
- `docs/api/ERROR_HANDLING.md`
- `docs/api/API_LOGBOOK.md`

### Desarrollo

- `docs/development/SETUP.md`
- `docs/development/CODING_STANDARDS.md`
- `docs/development/GIT_WORKFLOW.md`
- `docs/development/TESTING.md`

### Diseño

- `docs/design/README.md`
- `docs/design/DESIGN_SYSTEM.md`
- `docs/design/screenshots/README.md`

### Entrega

- `docs/delivery/CHECKLIST.md`
- `docs/delivery/APK.md`
- `docs/delivery/VIDEO.md`
- `docs/delivery/FINAL_PDF.md`
- `docs/delivery/DEFENSE.md`

Los documentos especializados deben cargarse cuando sean necesarios, no de manera indiscriminada.

## 6. Agent Skills

La ubicación canónica de los skills es `.agents/skills/`.

| Skill | Cuándo utilizarlo |
|---|---|
| flutter-development | Desarrollo general en Flutter |
| project-architecture | Estructura y componentes compartidos |
| api-integration | Consumo de endpoints |
| authentication | Cuenta, credenciales y sesión |
| clients-products | CRUD y consulta RNC |
| invoice-issuance | Emisión de facturas |
| invoice-management | Consultas, PDF y mapas |
| dashboard | Métricas y gráficos |
| camera-gps | Cámara, galería y ubicación |
| community | Noticias, videos y foro |
| ui-ux | Interfaces y experiencia de usuario |
| testing | Validación de funcionalidades |
| security | Datos sensibles y seguridad |
| git-workflow | Colaboración y ramas |
| apk-build | Compilación Android |
| code-review | Revisión de cambios |
| project-documentation | Documentación, estado, trazabilidad y preparación del backlog |
| academic-delivery | PDF final, video, QR y defensa académica |

Consultar el [catálogo de skills](.agents/skills/README.md) para abrir sus instrucciones. Mientras se prepara la estructura documental de la sección 5, utilizar los documentos existentes enlazados por cada skill; no asumir que las rutas propuestas ya están creadas.

Los skills pueden incluir instrucciones adicionales, referencias y scripts.

Cargar el skill más relevante para la tarea y cualquier otro estrictamente necesario.

No ejecutar scripts contenidos en skills sin revisar su propósito y efectos.

## 7. Technology and Architecture

Utilizar exclusivamente el stack confirmado por el repositorio.

La aplicación utiliza Flutter y Dart para Android.

La API REST del curso es el backend oficial.

La arquitectura está organizada por funcionalidades, incluyendo:

- Authentication.
- Clients.
- Products.
- Invoices.
- Dashboard.
- Profile.
- Community.

Respetar las capas, convenciones, dependencias y mecanismos de gestión de estado existentes.

No migrar a otra arquitectura o framework sin una decisión explícita del equipo.

### Architecture principles

- Separation of Concerns.
- Single Responsibility.
- Reutilización de componentes.
- Bajo acoplamiento.
- Alta cohesión.
- Simplicidad.
- Código testeable.
- Manejo centralizado de responsabilidades compartidas cuando corresponda.

Evitar colocar lógica de negocio compleja directamente en widgets.

Evitar duplicar clientes HTTP, modelos y componentes compartidos.

## 8. Academic Requirements

La rúbrica obligatoria contiene 20 puntos.

| Módulo | Puntos |
|---|---:|
| Cuenta y sesión | 3 |
| Clientes y productos | 3 |
| Emitir factura | 4 |
| Mis facturas | 3 |
| Dashboard | 2 |
| Cámara y notas | 2 |
| Contenido y comunidad | 2 |
| Calidad y presentación | 1 |
| Total | 20 |

Consultar RUBRIC.md para los criterios detallados.

Priorizar requisitos obligatorios sobre funcionalidades adicionales.

Una interfaz sin integración funcional no representa un requisito completado.

## 9. API Integration

Antes de implementar cualquier operación:

1. Identificar el endpoint oficial.
2. Consultar Swagger.
3. Verificar el método HTTP.
4. Verificar parámetros y encabezados.
5. Verificar el request body.
6. Verificar la respuesta.
7. Identificar códigos de error.
8. Implementar modelos y servicios compatibles.
9. Crear pruebas.
10. Validar con la API real cuando esté autorizado.

Si Swagger no está disponible o el contrato no está confirmado, documentar el bloqueo.

### Authorization

Antes de iniciar sesión utilizar la matrícula del capitán, siguiendo el formato confirmado por la API.

Después de iniciar sesión utilizar el token recibido.

Ambos deben enviarse mediante el encabezado Authorization según el mandato, sin introducir Bearer cuando el contrato no lo contempla.

No hardcodear la matrícula ni el token.

### Error handling

Manejar adecuadamente:

- Errores de conexión.
- Timeout.
- Errores de validación.
- Sesión vencida.
- HTTP 401.
- HTTP 429.
- Errores del servidor.
- Respuestas inesperadas.

Mostrar mensajes comprensibles y evitar exponer información técnica sensible al usuario.

### Electronic invoicing

- Utilizar exclusivamente los tipos de factura requeridos.
- Validar datos antes de emitir.
- Obtener la ubicación real del dispositivo.
- Evitar emisiones duplicadas.
- No repetir automáticamente una emisión incierta.
- Consultar el estado correspondiente antes de reintentar cuando el contrato lo permita.
- Verificar la respuesta DGII.
- Evitar pruebas masivas contra TesteCF.

No ejecutar emisiones reales de prueba únicamente para comprobar una modificación documental.

## 10. Security and Privacy

Está prohibido almacenar en Git:

- Contraseñas.
- Tokens de autenticación.
- Credenciales personales.
- Claves privadas.
- Secretos de firma Android.
- Información sensible de usuarios reales.
- Respuestas de API que contengan datos privados.

Utilizar almacenamiento seguro para información de sesión.

Solicitar permisos Android únicamente cuando la funcionalidad los necesite.

Manejar permisos denegados y evitar accesos innecesarios.

No desactivar la validación de certificados HTTPS para solucionar errores de conexión.

No incluir información sensible en logs, capturas de pantalla o pruebas.

No realizar solicitudes externas no relacionadas con el proyecto.

## 11. Team Responsibilities

Distribución propuesta:

| Integrante | Responsabilidad |
|---|---|
| César Ogando | Base, autenticación e integración |
| Rashel Roa Diaz | Clientes, productos y RNC |
| Jorge Luis Cordero Santana | Emisión, cálculos, GPS y estado DGII |
| Jostin Wilmer Perez Santana | Facturas, PDF, mapa y dashboard |
| Lenin Vladimir Calderon Arroyo | Perfil, cámara, adjuntos y comunidad |

Las asignaciones definitivas deben respetar las decisiones del equipo y Jira.

Los módulos compartidos deben modificarse cuidadosamente para evitar conflictos.

No asumir la identidad del usuario ni actuar como otro integrante.

No alterar automáticamente las asignaciones.

## 12. Development Workflow

Para cada tarea:

### Step 1 — Understand

Identificar el requerimiento, módulo y resultado esperado.

### Step 2 — Inspect

Revisar el código, estado de Git, documentación y pruebas.

### Step 3 — Load Context

Consultar los documentos y skills relevantes.

### Step 4 — Plan

Determinar cambios, dependencias, archivos afectados y riesgos.

### Step 5 — Implement

Realizar cambios pequeños, coherentes y limitados al alcance autorizado.

### Step 6 — Validate

Ejecutar análisis, formato y pruebas correspondientes.

### Step 7 — Review

Inspeccionar el diff, detectar regresiones y comprobar criterios de aceptación.

### Step 8 — Document

Actualizar el estado y documentación relevante.

### Step 9 — Report

Entregar un resumen verificable de cambios, pruebas y limitaciones.

## 13. Coding Standards

- Respetar el estilo existente de Dart.
- Utilizar nombres descriptivos.
- Mantener funciones enfocadas.
- Evitar duplicación.
- Respetar null safety.
- Evitar tipos dynamic cuando exista un tipo concreto adecuado.
- Manejar operaciones asíncronas correctamente.
- Liberar controladores y recursos cuando corresponda.
- Evitar valores hardcodeados innecesarios.
- Reutilizar componentes compartidos.
- Validar entradas del usuario.
- Evitar comentarios redundantes.
- Documentar decisiones no evidentes.

Utilizar comentarios para explicar decisiones complejas, no para repetir lo que hace el código.

## 14. UI and UX

Antes de diseñar o modificar una interfaz:

1. Leer `docs/design/README.md` y `docs/design/DESIGN_SYSTEM.md`.
2. Revisar la captura correspondiente en `docs/design/screenshots/` cuando esté disponible.
3. Reutilizar los tokens del tema central en `lib/app/theme.dart` y los componentes compartidos existentes.
4. No inventar una paleta o controles visuales locales si ya existe una alternativa en el sistema de diseño.
5. Si el agente no puede abrir las imágenes, seguir la especificación escrita y señalar cualquier decisión visual que no pueda confirmar.

Toda pantalla debe contemplar los estados aplicables:

- Loading.
- Success.
- Empty.
- Error.

Utilizar el sistema de diseño existente.

Mantener consistencia en:

- Colores.
- Tipografía.
- Espaciado.
- Botones.
- Formularios.
- Navegación.
- Mensajes.
- Iconografía.

No modificar el diseño global para resolver un problema exclusivamente local.

Considerar diferentes tamaños de pantalla Android, accesibilidad, teclado y permisos.

No utilizar datos simulados como sustituto permanente de información real.

## 15. Testing Strategy

Utilizar las pruebas correspondientes al cambio.

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Cuando corresponda:

```bash
flutter build apk --debug
```

Diferenciar pruebas simuladas de pruebas reales.

Las pruebas con mocks no garantizan que un endpoint funcione correctamente.

Para verificar funcionalidades dependientes de la API se requiere evidencia de integración real y, cuando lo exige la rúbrica, de la bitácora.

No falsificar resultados.

Si un comando no puede ejecutarse, indicar el motivo.

## 16. Git Rules

- Respetar la estrategia de ramas existente.
- Trabajar en ramas específicas.
- Mantener cambios enfocados.
- Utilizar Conventional Commits.
- Revisar el diff antes de finalizar.
- No realizar force push.
- No eliminar ramas ajenas.
- No realizar push directo a main.
- No fusionar pull requests sin autorización.
- No modificar historial compartido.
- No descartar cambios locales ajenos.

Los commits, push y merges requieren autorización del usuario cuando no formen parte explícita de la tarea.

Los pull requests deben incluir:

- Resumen.
- Requisito asociado.
- Cambios realizados.
- Pruebas ejecutadas.
- Evidencias cuando corresponda.
- Dependencias.
- Limitaciones conocidas.

## 17. Project Status

Mantener actualizado `docs/context/PROJECT_STATUS.md`.

Estados permitidos:

- NOT_STARTED.
- IN_PROGRESS.
- IN_REVIEW.
- BLOCKED.
- IMPLEMENTED.
- VERIFIED.

IMPLEMENTED significa que existe una implementación.

VERIFIED significa que se comprobaron los criterios de aceptación correspondientes.

No confundir implementación con verificación.

Registrar la rama y fecha de revisión.

Cuando existan cambios de otros integrantes todavía no integrados, identificarlos como tales.

## 18. Definition of Done

Una tarea puede considerarse terminada cuando:

- Cumple el alcance solicitado.
- Respeta los requisitos correspondientes.
- Respeta la arquitectura existente.
- No introduce errores conocidos.
- Maneja los estados de interfaz necesarios.
- Maneja errores de manera adecuada.
- No expone secretos.
- Tiene las pruebas correspondientes.
- Cuenta con análisis estático satisfactorio o limitaciones documentadas.
- Mantiene la documentación actualizada.
- Está preparada para revisión mediante pull request.

Las tareas académicas que requieren API, bitácora o teléfono físico no deben marcarse VERIFIED hasta cumplir dichas validaciones.

## 19. Android APK

La aplicación debe poder compilarse para Android.

APK de desarrollo:

```bash
flutter build apk --debug
```

APK de entrega:

```bash
flutter build apk --release
```

Verificar:

- Configuración Android.
- Permisos.
- Dependencias.
- Firma cuando corresponda.
- Instalación.
- Inicio de la aplicación.
- Navegación.
- Funcionamiento de módulos.
- Compatibilidad con la API.

No agregar archivos APK generados al historial Git innecesariamente.

Utilizar artifacts de GitHub Actions o un mecanismo de distribución autorizado.

## 20. Documentation Rules

La documentación debe permanecer sincronizada con el proyecto.

Actualizar exclusivamente los documentos afectados.

No duplicar información que ya tenga una fuente principal.

Registrar decisiones arquitectónicas importantes.

Marcar contratos pendientes de confirmar.

Mantener rutas relativas y portables.

No utilizar rutas absolutas de un integrante como requisito para ejecutar el proyecto.

Escribir documentación técnica en español.

## 21. Multi-Agent Compatibility

AGENTS.md es la fuente principal de instrucciones compartidas.

- Codex: AGENTS.md y .agents/skills/.
- Antigravity: AGENTS.md y .agents/skills/.
- Claude Code: CLAUDE.md y .claude/skills/.

Las copias de skills para otros agentes deben sincronizarse con la fuente canónica.

No mantener versiones contradictorias de las mismas instrucciones.

No depender de memoria de conversaciones privadas para comprender el proyecto.

El contexto necesario debe estar versionado en el repositorio.

Si un agente no descubre automáticamente un archivo, consultarlo explícitamente.

## 22. Scope Control

No introducir sin autorización:

- Backend propio.
- Docker.
- Kubernetes.
- Firebase.
- Supabase.
- Nuevas plataformas.
- Migraciones de arquitectura.
- Nuevos servicios externos.
- Dependencias innecesarias.
- Funcionalidades fuera de la rúbrica.

Priorizar soluciones sencillas, compatibles y mantenibles.

## 23. Final Agent Response

Al finalizar una tarea, reportar:

### Summary

Descripción breve de lo realizado.

### Files Changed

Archivos creados y modificados.

### Validation

Comandos ejecutados y resultados reales.

### Requirements

Requisitos o criterios cubiertos.

### Pending Items

Trabajo pendiente.

### Risks and Blockers

Errores, dependencias, contratos no confirmados y limitaciones.

### Next Step

Siguiente acción recomendada.

Nunca afirmar que una funcionalidad está completada o verificada sin evidencia suficiente.

---

## Golden Rule

Understand before implementing.

Verify before claiming success.

Respect the existing project.

Protect the work of the team.

Keep the application simple, functional and maintainable.
