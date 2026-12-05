import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'picked_photo.dart';

enum PhotoSource { camera, gallery }

enum PhotoPickFailure {
  cameraPermissionDenied,
  galleryPermissionDenied,
  cameraUnavailable,
  unsupportedFormat,
  unknown,
}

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

abstract interface class PhotoPicker {
  Future<PhotoPickResult> pick(PhotoSource source);
  Future<PickedPhoto?> recoverLost();
  Future<void> discard(PickedPhoto photo);
}

class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({
    ImagePicker? picker,
    this.maxSide = 1024,
    this.quality = 85,
  }) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  final double maxSide;
  final int quality;

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: quality,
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
      // The file is a temporary plugin cache copy.
    }
  }

  PhotoPickResult _fromPath(String path) {
    final mime = PhotoFormats.mimeTypeFor(path);
    if (mime == null) {
      return const PhotoPickFailed(
        PhotoPickFailure.unsupportedFormat,
        'Ese formato no es compatible. Elige JPG, PNG o WebP.',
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
        'camera_access_denied' ||
        'camera_access_restricted' => const PhotoPickFailed(
          PhotoPickFailure.cameraPermissionDenied,
          'No se concedió el permiso de la cámara.',
        ),
        'photo_access_denied' ||
        'photo_access_restricted' => const PhotoPickFailed(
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
