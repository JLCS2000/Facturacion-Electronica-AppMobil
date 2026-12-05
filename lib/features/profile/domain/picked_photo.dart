/// Imagen elegida o tomada por el usuario, lista para subirse.
class PickedPhoto {
  const PickedPhoto({
    required this.path,
    required this.fileName,
    required this.mimeType,
  });

  final String path;
  final String fileName;
  final String mimeType;
}

/// Formatos que el cliente sabe nombrar al enviar el archivo.
///
/// Los tipos y el tamaño que acepta el servidor deben confirmarse en Swagger
/// (ver `docs/perfil.md`); aquí no se fija ningún límite de la API. Si el
/// servidor rechaza la imagen, se muestra su respuesta.
abstract final class PhotoFormats {
  static const _mimeByExtension = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  /// Nombre del archivo sin directorios.
  static String fileNameOf(String path) {
    final parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
  }

  /// MIME según la extensión, o `null` si el formato no es compatible.
  static String? mimeTypeFor(String path) {
    final name = fileNameOf(path);
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return null;
    return _mimeByExtension[name.substring(dot + 1).toLowerCase()];
  }
}
