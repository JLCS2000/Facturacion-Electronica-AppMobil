import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/picked_photo.dart';

enum PhotoSource { camera, gallery }

enum PhotoPickFailure {
  cameraPermissionDenied,
  galleryPermissionDenied,
  cameraUnavailable,
  unsupportedFormat,
  unknown,
}

/// Resultado de elegir una imagen. Cancelar es un resultado normal, no un error.
sealed class PhotoPickResult {
  const PhotoPickResult();
}

final class PhotoPicked extends PhotoPickResult {
  const PhotoPicked(this.photo);
  final PickedPhoto photo;
}

final class PhotoPickCancelled extends PhotoPickResult {
  const PhotoPickCancelled();
}

final class PhotoPickFailed extends PhotoPickResult {
  const PhotoPickFailed(this.failure, this.message);
  final PhotoPickFailure failure;
  final String message;

  bool get isPermission =>
      failure == PhotoPickFailure.cameraPermissionDenied ||
      failure == PhotoPickFailure.galleryPermissionDenied;
}

/// Contrato para tomar o elegir una imagen; permite sustituirlo en pruebas.
abstract interface class PhotoPicker {
  Future<PhotoPickResult> pick(PhotoSource source);

  /// Recupera una foto si Android destruyó la actividad mientras se usaba la
  /// cámara. Devuelve `null` si no hay nada pendiente.
  Future<PickedPhoto?> recoverLost();

  /// Elimina la copia temporal de la imagen (privacidad).
  Future<void> discard(PickedPhoto photo);
}

/// Implementación con `image_picker`.
///
/// La cámara se abre con la app de cámara del sistema y la galería con el
/// selector de fotos del sistema, por lo que no se declaran permisos de cámara
/// ni de almacenamiento en el manifiesto. Los códigos de denegación se tratan
/// igualmente por si otro plugin añade el permiso de cámara más adelante.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  // Decisión de la app (no un límite de la API): una foto de perfil no
  // necesita más resolución y así la subida es más liviana.
  static const _maxSide = 1024.0;
  static const _quality = 85;

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        requestFullMetadata: false,
      );
      if (file == null) return const PhotoPickCancelled();
      return _fromPath(file.path);
    } on PlatformException catch (e) {
      return _fromPlatformException(e);
    } catch (_) {
      return const PhotoPickFailed(
        PhotoPickFailure.unknown,
        'No fue posible obtener la imagen. Inténtalo de nuevo.',
      );
    }
  }

  @override
  Future<PickedPhoto?> recoverLost() async {
    try {
      final response = await _picker.retrieveLostData();
      final file = response.file;
      if (response.isEmpty || file == null) return null;
      final result = _fromPath(file.path);
      return result is PhotoPicked ? result.photo : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> discard(PickedPhoto photo) async {
    try {
      final file = File(photo.path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Es una copia temporal en caché: si no se puede borrar, no es crítico.
    }
  }

  PhotoPickResult _fromPath(String path) {
    final mime = PhotoFormats.mimeTypeFor(path);
    if (mime == null) {
      return const PhotoPickFailed(
        PhotoPickFailure.unsupportedFormat,
        'Ese formato de imagen no es compatible. Elige una imagen JPG o PNG.',
      );
    }
    return PhotoPicked(
      PickedPhoto(
        path: path,
        fileName: PhotoFormats.fileNameOf(path),
        mimeType: mime,
      ),
    );
  }

  PhotoPickResult _fromPlatformException(PlatformException e) =>
      switch (e.code) {
        'camera_access_denied' || 'camera_access_restricted' =>
          const PhotoPickFailed(
            PhotoPickFailure.cameraPermissionDenied,
            'No se concedió el permiso de la cámara.',
          ),
        'photo_access_denied' || 'photo_access_restricted' =>
          const PhotoPickFailed(
            PhotoPickFailure.galleryPermissionDenied,
            'No se concedió el acceso a tus fotos.',
          ),
        'no_available_camera' => const PhotoPickFailed(
          PhotoPickFailure.cameraUnavailable,
          'Este dispositivo no tiene una cámara disponible.',
        ),
        _ => const PhotoPickFailed(
          PhotoPickFailure.unknown,
          'No fue posible obtener la imagen. Inténtalo de nuevo.',
        ),
      };
}
