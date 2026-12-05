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

abstract final class PhotoFormats {
  static const maxUploadBytes = 6 * 1024 * 1024;

  static const _mimeByExtension = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  static String fileNameOf(String path) {
    final parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
  }

  static String? mimeTypeFor(String path) {
    final name = fileNameOf(path);
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return null;
    return _mimeByExtension[name.substring(dot + 1).toLowerCase()];
  }
}
