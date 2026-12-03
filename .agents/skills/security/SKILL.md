---
name: security
description: "Revisar o corregir exposición de credenciales, sesión, archivos y permisos de FACe cuando la tarea involucre datos sensibles o una revisión de seguridad."
---

# Seguridad aplicada a FACe

## Inspección dirigida
Leer [reglas del proyecto](../../../AGENTS.md), [sesión](../../../docs/autenticacion.md) y el diff relevante. Limitar la revisión al alcance solicitado y riesgos concretos; no exigir servicios o auditorías nuevas para una modificación rutinaria.

## Puntos de control
- Token en SessionStore/almacenamiento seguro; contraseñas y clave temporal solo el tiempo necesario. No incluirlas en fixtures, errores, analytics o logs.
- Authorization sin token en URL. Compartir PDF mediante mecanismo documentado sin filtrar cabeceras ni enlaces privados indebidamente.
- `--dart-define` es configuración extraíble del APK; no un almacén de secretos. Mantener CAPTAIN_ENROLLMENT configurable y no introducir credenciales allí.
- Revisar archivos temporales, fotos y datos GPS. Conceder únicamente permisos Android necesarios; no pedir almacenamiento general por comodidad.
- Mantener HTTPS con validación de certificados. No resolver fallos de conexión desactivándola.
- Mantener claves de firma fuera de Git y revisar `.gitignore` al configurar firma. No imprimir contenido sensible al buscar secretos; reportar ruta y naturaleza del problema.
- Si se detecta un secreto ya publicado, contener la exposición y comunicar necesidad de rotación por su propietario; no reescribir historial compartido sin autorización.
- No usar claves privadas del backend ni intentar realizar firma fiscal en el cliente: la API del curso es el backend.

## Resultado
Reportar hallazgos verificables con archivo, impacto y corrección mínima. Comprobar que una corrección preserve sesión/errores y documentar lo que no pudo verificarse. No afirmar ausencia absoluta de vulnerabilidades.
