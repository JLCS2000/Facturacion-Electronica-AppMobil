# Mis facturas: adjuntar fotos

`InvoicesPage` obtiene facturas paginadas del servidor. Al abrir una factura, `InvoiceAttachmentsPage` consulta sus adjuntos y permite tomar o elegir una foto, revisar la vista previa y subirla al recurso asociado a ese ID. El servidor confirma la subida y la pantalla vuelve a consultar los adjuntos.

La carga usa `POST /facturas/{id}/adjuntos` con el campo de archivo `archivo` y los campos `categoria=foto` y `descripcion`. El tamaño se limita a 6 MB; la pantalla informa progreso, permite cancelar, y maneja permisos, errores y estados vacíos. Las URLs de adjuntos documentadas son públicas, por lo que las imágenes se recuperan sin enviar el token.

Las pruebas simuladas están en `test/invoices_test.dart`. Esta implementación cubre el adjunto fotográfico de SCRUM-31, pero no completa el módulo general de Mis facturas: faltan detalle de factura, PDF, compartir y mapa. Pendiente para marcar el adjunto VERIFIED: verificar subida y recuperación con API real, bitácora y cámara/galería en Android.
