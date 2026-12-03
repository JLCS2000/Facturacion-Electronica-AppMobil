# Plan de módulos

| Responsable propuesto | Alcance | Criterios mínimos |
| --- | --- | --- |
| César | Autenticación, configuración, red e integración | Registro, login, recuperación y cambio de clave, logout, token seguro y 401; errores comunes |
| Rashel | Clientes y productos | CRUD, búsqueda, consulta RNC y validación |
| Jorge | Emisión | Tipos 31/32, cliente, partidas, totales, GPS real, emisión única y estado final |
| Jostin | Facturas y dashboard | Lista paginada, detalle, PDF, compartir, mapa, indicadores y gráfico |
| Lenin Vladimir | Perfil y comunidad | Foto de perfil; adjuntar foto a factura; noticias, videos y foro |

Cada módulo debe compilar, manejar carga/errores y estar probado en Android con la API y su bitácora cuando corresponda. Cada integrante revisa al menos un PR y debe comprender el flujo completo para la defensa.

## Orden recomendado

1. Confirmar datos de equipo, matrícula del capitán y fecha del foro. Configurar repositorio, colaboradores y protección de main.
2. Acordar interfaz del cliente HTTP, manejo de errores y sesión; construir autenticación antes de integrar peticiones autenticadas.
3. Desarrollar módulos en paralelo sobre contratos acordados; integrar PR pequeños.
4. Verificar comportamiento con pocos datos y emisiones controladas; permisos, conectividad, errores, paginación y llamadas al portal.
5. Construir APK e instalar en otro teléfono. Preparar video con participación de los cinco, PDF con nombres, matrículas y fotos y enlaces/QR funcionales al repo, APK y video. Ensayar defensa.

Pendiente: fechas oficiales, identificador Android definitivo, revisión cruzada por módulo, icono con cinco avatares, foto de cada integrante y enlaces finales. El valor de matrícula publicado en el listado puede requerir formato distinto en API; confirmar antes de configurar.
