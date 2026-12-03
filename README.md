# FACe · Facturación electrónica

Base Flutter para Android del Grupo 6 – Los Devs. El objetivo es emitir e-CF en el entorno de pruebas DGII a través de la API del curso. Esta versión incluye la base de autenticación y sesión con la API; los demás módulos son marcadores pendientes. La integración de autenticación aún requiere verificación con una cuenta real del curso.

## Equipo

- César Ogando (2024-2485), capitán e integración.
- Rashel Roa Diaz (2024-1760), clientes y productos.
- Jorge Luis Cordero Santana (2018-7044), emisión.
- Jostin Wilmer Perez Santana (2022-1096), facturas y dashboard.
- Lenin Vladimir Calderon Arroyo (2023-1403), perfil y comunidad.

Asignaciones propuestas; el grupo puede ajustarlas. Todos revisan e integran.

## Preparación

1. Instalar Git, Flutter estable **3.47.7**, Android Studio y Android SDK; ejecutar `flutter doctor` y resolver los avisos. Aceptar licencias Android con `flutter doctor --android-licenses` cuando corresponda.
2. Clonar este repositorio y abrirlo en el editor.
3. Ejecutar `flutter pub get`, `flutter analyze`, `flutter test` y `flutter run` con un dispositivo Android conectado o emulador.
4. Para la integración futura: `flutter run --dart-define=CAPTAIN_ENROLLMENT=VALOR_CONFIRMADO`. URL opcional: `--dart-define=API_BASE_URL=https://factura.ia3x.com/apix`. La configuración se puede extraer del APK; no poner secretos en ella.
5. Compilar con `flutter build apk --release` y probar la instalación en otro dispositivo. La firma y distribución final se deben acordar antes de la entrega.

El identificador Android `com.example.face_app` y el icono Flutter son provisionales: acordar identificador y crear icono con los cinco avatares antes de entregar. El permiso de red está configurado; GPS y cámara deben agregarse al implementar esos módulos y comprobar sus requisitos de Android.

## Documentación

- [Arquitectura y contratos de trabajo](docs/arquitectura.md)
- [Modelo de dominio y clases](docs/modelo-dominio.md)
- [Contrato de autenticación y sesión](docs/autenticacion.md)
- [Swagger y API del curso](docs/api.md)
- [Flujo de Git y revisión](CONTRIBUTING.md)
- [Plan de módulos y aceptación](docs/plan.md)
- [Mandato del curso](https://factura.ia3x.com/final/)
- [Swagger oficial](https://factura.ia3x.com/apix/docs)

No registrar tokens, contraseñas ni datos sensibles en código, commits, capturas o logs. La matrícula demo no cuenta para la evaluación. Las emisiones crean comprobantes en TesteCF: evitar pruebas repetitivas.
