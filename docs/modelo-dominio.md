# FACe: modelo de dominio y diagrama de clases

Estado: propuesta inicial para discusión del equipo. Fuente: [Swagger de la API del curso](https://factura.ia3x.com/apix/docs) y [OpenAPI](https://factura.ia3x.com/apix/docs/openapi.yaml), consultados el 3 de diciembre de 2026. Incluye los módulos obligatorios mediante diagramas separados y una matriz de trazabilidad con la rúbrica.

El diagrama representa conceptos de la aplicación, no la base de datos interna del servidor ni clases Dart ya implementadas. Los atributos son una selección; la nulabilidad y los contratos definitivos se revisarán al implementar cada operación.

```mermaid
classDiagram
    class Usuario {
        +String id
        +String nombre
        +String apellido
        +String correo
        +String matricula
        +String fotoUrl
    }
    class Cliente {
        +String id
        +String nombre
        +String rnc
        +String correo
        +String telefono
        +String direccion
    }
    class Producto {
        +String id
        +String nombre
        +String codigo
        +Decimal precio
        +int tasaItbis
        +bool activo
    }
    class Factura {
        +String id
        +String uid
        +String tipoEcf
        +String ncf
        +Date fechaEmision
        +Decimal subtotal
        +Decimal totalItbis
        +Decimal total
        +String estadoDgii
    }
    class Receptor {
        +String rnc
        +String razonSocial
        +String direccion
    }
    class DetalleFactura {
        +String descripcion
        +Decimal cantidad
        +Decimal precioUnitario
        +Decimal descuento
        +int tasaItbis
        +Decimal itbis
        +Decimal subtotal
    }
    class Ubicacion {
        +Number latitud
        +Number longitud
    }
    class Adjunto {
        +String id
        +String categoria
        +String descripcion
        +String url
        +String mime
    }
    Factura "1" *-- "1..*" DetalleFactura : contiene
    Factura "1" *-- "1" Ubicacion : registra
    Factura "1" *-- "0..1" Receptor : identifica
    Factura "1" o-- "0..*" Adjunto : incluye
    Cliente "0..1" ..> "0..*" Factura : puede seleccionarse
    Producto "0..1" ..> "0..*" DetalleFactura : puede originar
```

`Decimal` es un tipo conceptual para dinero y cantidades, no un tipo nativo de Dart. El equipo deberá elegir una representación decimal precisa y contrastar redondeos con la API. `Date` y `Number` también son tipos conceptuales; los DTO deben respetar los formatos del contrato. Las clases representan datos, por lo que no se incluyen métodos CRUD o llamadas HTTP en las entidades.

## Cómo leer el modelo

- **Usuario** representa la cuenta que inicia sesión. El token pertenece a la sesión y no se incorpora al perfil; su manejo se representa por separado.
- **Cliente** y **Producto** son elementos del catálogo. Los identificadores y códigos se representan como texto; RNC no debe convertirse a número.
- **Factura** agrupa sus partidas, ubicación, datos del receptor y posibles adjuntos. El modelo propone al menos una partida válida para emitir; el esquema OpenAPI exige el campo `items`, pero no expresa `minItems`, por lo que se debe comprobar la validación real.
- **Receptor** guarda los datos mostrados en una factura, evitando depender del estado actual del catálogo. Swagger devuelve un objeto `receptor` y acepta un `cliente_id` opcional o datos directos. La disponibilidad de cada dato depende del tipo de comprobante.
- Una partida puede enviarse con `producto_id` o con descripción y precio; la respuesta de factura documentada no garantiza que devuelva `producto_id`. La flecha hacia Producto es una relación conceptual de origen, no una clave persistida garantizada ni una relación de base de datos.
- La asociación entre cliente y factura es conceptual: enviar `cliente_id` es opcional y la respuesta documentada no garantiza su devolución. Una factura puede emitirse con datos del receptor directamente, según tipo y validaciones.
- La ubicación real se exige en la solicitud de emisión (`latitud`, `longitud`). Los adjuntos son opcionales. La disponibilidad de campos en respuestas debe comprobarse en cada endpoint.

## Solicitud y respuesta

La API distingue `FacturaNueva` de `Factura`: la primera requiere `tipo_ecf`, `items`, `latitud` y `longitud`; la segunda incluye datos resultantes como `id`, `ncf`, totales y estado. No asumir que todos esos valores existen antes de la emisión. El `uid` de la solicitud es opcional y sirve para evitar duplicados en reintentos; conservar el mismo para un mismo intento y consultar el resultado antes de repetir una emisión incierta.

La rúbrica pide tipos 31 y 32. Para 31, Swagger indica requisitos de RNC y razón social del receptor. Confirmar todos los campos, valores opcionales, validaciones y estados en Swagger y mediante pruebas controladas antes de implementar. No realizar emisiones en bucle.

## Cuenta y sesión

Los objetos de entrada y respuesta siguientes son propuestas para separar responsabilidades; los nombres Dart definitivos se acuerdan al implementar. `Sesion` no se registra en logs ni se guarda en texto plano. Las contraseñas solo viven el tiempo necesario para la operación y no forman parte de `Usuario`.

```mermaid
classDiagram
    class Usuario {
        +String id
        +String correo
        +String nombre
        +String apellido
        +String matricula
        +String fotoUrl
    }
    class Sesion {
        +String token
        +DateTime expira
        +bool debeCambiarClave
    }
    class DatosRegistro {
        +String correo
        +String nombre
        +String apellido
        +String clave
    }
    class Credenciales {
        +String correo
        +String clave
    }
    class RespuestaRecuperacion {
        +String mensaje
        +String claveTemporal
    }
    class DatosCambioClave {
        +String actual
        +String nueva
    }
    Sesion "0..1" --> "1" Usuario : identifica
```

- `POST /usuarios`: recibe correo, nombre, apellido y clave; requiere matrícula. `POST /auth/login`: recibe correo y clave, devuelve token, expiración, indicador de cambio y usuario.
- `POST /auth/reset`: recibe correo y devuelve clave temporal según el resultado; al iniciar con ella se debe cambiar la clave. `POST /auth/cambiar-clave`: recibe nueva y, salvo sesión con clave temporal, actual. `POST /auth/logout` cierra la sesión.
- Antes de iniciar sesión se usa la matrícula en `Authorization`; después se usa el token sin prefijo, conforme al mandato. En una petición autenticada, `401` elimina la sesión local y devuelve al login. Un `401` de login significa credenciales incorrectas: mostrar el error, no tratarlo como vencimiento de una sesión existente.
- `Sesion` modela el estado local que resulta de la respuesta de login; no es un recurso ni un esquema llamado así en la API. La persistencia segura y el flujo de cambio son responsabilidades de servicios y pantallas, no de `Usuario`.

## Solicitudes y resultados de facturación

El diagrama principal representa una factura ya emitida. Esta vista separa sus datos de entrada, el cálculo previo y el estado que devuelve el servicio; evita exigir un NCF antes de emitir.

```mermaid
classDiagram
    class SolicitudFactura {
        +String tipoEcf
        +String clienteId
        +String rncReceptor
        +String razonSocialReceptor
        +String direccionReceptor
        +Number latitud
        +Number longitud
        +String uid
    }
    class ItemSolicitud {
        +String productoId
        +String descripcion
        +Decimal cantidad
        +Decimal precioUnitario
        +int tasaItbis
        +Decimal descuento
    }
    class CalculoFactura {
        +int cantidadItems
        +Decimal subtotal
        +Decimal totalItbis
        +Decimal total
        +bool validaParaEmitir
    }
    class EstadoFactura {
        +String ncf
        +String trackId
        +String estadoDgii
        +bool esFinal
        +String mensajeDgii
    }
    class PaginaFacturas {
        +int total
        +int pagina
        +List~Factura~ facturas
    }
    class Factura
    SolicitudFactura "1" *-- "1..*" ItemSolicitud : propone
    PaginaFacturas "1" o-- "0..*" Factura : contiene
```

`SolicitudFactura` corresponde conceptualmente a `FacturaNueva`; `ItemSolicitud` corresponde a `Item`; `CalculoFactura` resume el esquema `Calculo`. En emisión se requieren `tipo_ecf`, `items`, `latitud` y `longitud`; el diagrama propone una o más partidas válidas como regla de aplicación, a comprobar contra el servidor. `clienteId`, datos directos y `productoId` son opciones sujetas a las validaciones del tipo; no son todos obligatorios simultáneamente. Los campos pueden ser opcionales o ausentes: determinar nulabilidad y reglas en cada contrato, sin inferirlas de este diagrama.

`POST /facturas/calcular` permite contrastar el resumen previo; `POST /facturas` emite; `GET /facturas/{id}/estado` devuelve `es_final` y demás datos. Consultar cada 3 segundos hasta el estado final, con cancelación al abandonar la pantalla, sin duplicar emisiones. `GET /facturas` documenta `total`, `pagina` y `facturas`; `GET /facturas/{id}/pdf` devuelve PDF binario. `EstadoFactura` y `PaginaFacturas` son modelos de respuesta propuestos, no esquemas independientes declarados con esos nombres en Swagger.

## Dashboard

```mermaid
classDiagram
    class Estadisticas {
        +RangoFechas rango
        +ResumenEstadisticas resumen
        +List~PuntoSerie~ porDia
        +List~PuntoSerie~ porMes
    }
    class RangoFechas {
        +Date desde
        +Date hasta
    }
    class ResumenEstadisticas {
        +int facturas
        +Decimal total
        +Decimal itbis
        +Decimal promedio
    }
    class PuntoSerie {
        +String periodo
        +int cantidad
        +Decimal total
        +Decimal itbis
    }
    Estadisticas "1" *-- "1" ResumenEstadisticas : incluye
    Estadisticas "1" *-- "1" RangoFechas : corresponde a
    Estadisticas "1" *-- "0..*" PuntoSerie : presenta
```

Modelos de respuesta propuestos a partir de `GET /estadisticas`: el servicio también devuelve agrupaciones por estado, tipo, forma de pago y listas de clientes y productos. El resumen excluye facturas rechazadas según la descripción del endpoint; confirmar en pruebas cualquier comportamiento de agrupación. Los puntos alimentan gráficos; mostrar rango, carga, error y ausencia de datos corresponde a la interfaz.

## Noticias, videos y foro

```mermaid
classDiagram
    class Noticia {
        +int id
        +String titulo
        +String descripcion
        +String imagen
        +String fecha
        +String url
        +String contenido
    }
    class Video {
        +String id
        +String nombre
        +String codigoYoutube
        +String url
        +String embed
        +String miniatura
    }
    class Pregunta {
        +String id
        +String titulo
        +String contenido
        +String autor
        +String usuarioId
        +String matricula
        +int totalRespuestas
        +DateTime creado
    }
    class RespuestaForo {
        +String id
        +String contenido
        +String autor
        +String usuarioId
        +String matricula
        +DateTime creado
    }
    Pregunta "1" *-- "0..*" RespuestaForo : contiene
```

Swagger documenta `contenido` en el detalle de noticia; no se presupone disponible en el listado. El foro entrega autor como texto e identificadores; no se supone que siempre incluya un objeto `Usuario`. Las respuestas pueden estar ausentes del listado y se consultan en el detalle. Publicar preguntas y respuestas requiere token; la lectura de noticias, videos y foro se documenta con matrícula. Revisar el contrato vigente por operación al integrar.

## Servicios y funciones de la aplicación

Las siguientes clases son **propuestas de diseño**, no endpoints ni clases ya implementadas. Sus métodos se muestran como responsabilidades y se definirán al acordar firmas y manejo de errores. Los controladores y pantallas gestionan estado de carga, formularios, mensajes y navegación.

```mermaid
classDiagram
    class ClienteApi {
        +enviarSolicitud()
    }
    class ServicioSesion {
        +registrar()
        +iniciarSesion()
        +recuperarClave()
        +cambiarClave()
        +cerrarSesion()
    }
    class AlmacenSesion {
        +guardarToken()
        +leerToken()
        +eliminarToken()
    }
    class ServicioCatalogos {
        +gestionarClientes()
        +consultarRnc()
        +gestionarProductos()
    }
    class ServicioFacturas {
        +calcular()
        +emitir()
        +consultarEstado()
        +listarYConsultar()
        +obtenerPdf()
        +compartir()
    }
    class ServicioDispositivo {
        +obtenerUbicacion()
        +seleccionarImagen()
    }
    class ServicioMultimedia {
        +actualizarFotoPerfil()
        +adjuntarFoto()
    }
    class ServicioDashboard {
        +consultarEstadisticas()
    }
    class ServicioComunidad {
        +consultarNoticiasYVideos()
        +consultarForo()
        +publicarPreguntaYRespuesta()
    }
    ServicioSesion ..> ClienteApi
    ServicioSesion ..> AlmacenSesion
    ServicioCatalogos ..> ClienteApi
    ServicioFacturas ..> ClienteApi
    ServicioMultimedia ..> ClienteApi
    ServicioDashboard ..> ClienteApi
    ServicioComunidad ..> ClienteApi
```

El mapa utiliza ubicaciones guardadas de las facturas; abrir o compartir PDF requiere un flujo de archivos y plataforma. Cámara/galería y GPS requieren permisos según plataforma. La propuesta para el requisito VI es foto de perfil y **adjuntar foto a factura**; esta última debe implementarse y demostrarse. `POST /auth/me/foto` usa `foto`; `POST /facturas/{id}/adjuntos` usa `archivo`, según Swagger. No se presupone implementada ninguna función por estar en el diagrama.

## Trazabilidad con la rúbrica

| Módulo | Modelos relevantes | Flujos y validación pendientes |
| --- | --- | --- |
| I. Cuenta y sesión | Usuario, Sesion, Credenciales, DatosRegistro, RespuestaRecuperacion, DatosCambioClave | Registro, login, clave temporal, cambio, cierre, almacenamiento seguro y 401 autenticado. |
| II. Clientes y productos | Cliente, Producto | Búsqueda y CRUD; consulta RNC al crear cliente. |
| III. Emisión | SolicitudFactura, ItemSolicitud, CalculoFactura, Factura, Receptor, Ubicacion, EstadoFactura | Tipos 31/32, totales previos, GPS real, emisión, respuesta DGII, estado final y evitar duplicados. |
| IV. Mis facturas | PaginaFacturas, Factura, DetalleFactura, Ubicacion | Lista paginada, detalle, PDF, compartir y mapa con marcadores. |
| V. Dashboard | Estadisticas, ResumenEstadisticas, RangoFechas, PuntoSerie | Totales, ITBIS, cantidad y al menos un gráfico útil. |
| VI. Cámara y notas | Usuario, Adjunto | Foto de perfil y al menos una función adicional: se propone adjuntar foto a factura. |
| VII. Comunidad | Noticia, Video, Pregunta, RespuestaForo | Lista/detalle de noticias, miniatura y reproducción de videos, consultar, preguntar y responder en foro. |
| VIII. Calidad | No exige una entidad específica | Icono con cinco avatares, diseño coherente, carga, errores claros y validaciones en APK. |

## Convenciones y decisiones pendientes

- Los nombres de propiedades del diagrama usan `camelCase`; los DTO deberán mapear los nombres `snake_case` del JSON. Las clases no son el contrato completo ni garantizan que todos los campos estén presentes en todas las respuestas.
- `Decimal` es conceptual; elegir precisión, representación y redondeo antes de implementar cálculos. `Date` y `Number` también son conceptuales. Definir nulabilidad a partir de `required`, `nullable`, respuestas reales y reglas de negocio; no tratar la ausencia de `?` en el diagrama como garantía del servidor.
- Los ejemplos de servicios no dictan bibliotecas ni firmas definitivas. Definir una forma común de representar errores, paginación y cancelación antes del trabajo paralelo.
- Abrir PDF, compartir, tomar fotografía, renderizar mapa/gráfico, validación y navegación son comportamientos, no requieren inventar tablas. Los endpoints y estructuras pueden cambiar: Swagger vigente manda sobre esta propuesta.

## Siguientes pasos

1. Revisar el diagrama y la matriz con el equipo; acordar nombres y contratos compartidos.
2. Documentar en detalle el contrato de autenticación y la gestión segura de sesión antes de implementar el cliente HTTP común.
3. Definir los DTO de cada módulo contrastando Swagger; agregar pruebas útiles de serialización y validación al implementar.
4. Integrar por ramas y pull requests, y verificar la rúbrica en Android con peticiones controladas y la bitácora del curso.
