import 'dart:io';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/media/picked_photo.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/user_profile.dart';
import 'photo_picker.dart';

enum PhotoStatus { idle, picking, uploading }

/// Estado y reglas del perfil y de la foto de perfil.
///
/// Contrato (docs/perfil.md): `GET /auth/me` y `POST /auth/me/foto` con el
/// campo multipart `foto`. La foto que se muestra es la que informa el
/// servidor; la imagen local solo se usa como vista previa mientras sube.
class ProfileController extends ChangeNotifier {
  ProfileController({required this.auth, PhotoPicker? picker})
    : picker = picker ?? ImagePickerPhotoPicker(maxSide: 512);

  final AuthController auth;
  final PhotoPicker picker;

  UserProfile? profile;
  bool loading = true;
  String? loadError;

  PhotoStatus photoStatus = PhotoStatus.idle;

  /// Avance de la subida entre 0 y 1; `null` si aún no se conoce.
  double? progress;

  /// Imagen local en vuelo, solo para vista previa; no es la foto confirmada.
  PickedPhoto? uploading;
  String? photoError;
  String? photoNotice;

  /// Verdadero si [photoNotice] confirma un éxito; falso para avisos neutros.
  bool photoNoticeIsSuccess = false;

  /// Cambia con cada foto confirmada para refrescar la imagen en pantalla.
  int photoRevision = 0;

  CancelToken? _cancel;
  bool _disposed = false;

  bool get busy => photoStatus != PhotoStatus.idle;

  Future<void> load() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      final json = await auth.authenticatedRequest('GET', '/auth/me');
      final parsed = UserProfile.fromResponse(json);
      if (parsed == null) {
        loadError = 'La respuesta del perfil está incompleta.';
      } else {
        profile = parsed;
      }
    } on ApiException catch (e) {
      loadError = e.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Abre cámara o galería. Cancelar devuelve [PhotoPickCancelled] sin error.
  Future<PhotoPickResult> pick(PhotoSource source) async {
    if (busy) return const PhotoPickCancelled();
    photoStatus = PhotoStatus.picking;
    photoError = null;
    photoNotice = null;
    photoNoticeIsSuccess = false;
    notifyListeners();
    try {
      final result = await picker.pick(source);
      // Los permisos se explican en un diálogo propio, no como error genérico.
      if (result is PhotoPickFailed && !result.isPermission) {
        photoError = result.message;
      }
      return result;
    } finally {
      photoStatus = PhotoStatus.idle;
      notifyListeners();
    }
  }

  /// Recupera una foto perdida si Android destruyó la actividad en la cámara.
  Future<PickedPhoto?> recoverLostPhoto() => picker.recoverLost();

  /// Sube [photo]. Ignora la llamada si ya hay otra operación en curso para
  /// no duplicar subidas. Devuelve `true` solo si el servidor la confirmó.
  Future<bool> upload(PickedPhoto photo) async {
    if (busy) return false;
    photoStatus = PhotoStatus.uploading;
    progress = null;
    uploading = photo;
    photoError = null;
    photoNotice = null;
    photoNoticeIsSuccess = false;
    final cancel = CancelToken();
    _cancel = cancel;
    notifyListeners();
    var confirmed = false;
    try {
      final bytes = await File(photo.path).length();
      if (bytes == 0) {
        photoError = 'La imagen seleccionada está vacía.';
        return false;
      }
      if (bytes > PhotoFormats.maxUploadBytes) {
        photoError = 'La imagen supera el límite de 6 MB.';
        return false;
      }
      final response = await auth.authenticatedUpload(
        '/auth/me/foto',
        fieldName: 'foto',
        filePath: photo.path,
        fileName: photo.fileName,
        mimeType: photo.mimeType,
        cancelToken: cancel,
        onSendProgress: (sent, total) {
          if (total > 0) {
            progress = sent / total;
            notifyListeners();
          }
        },
      );
      confirmed = await _applyServerPhoto(response);
    } on ApiException catch (e) {
      if (e.isCancelled) {
        photoNotice = 'Subida cancelada.';
      } else {
        photoError = _uploadMessage(e);
      }
    } catch (_) {
      photoError = 'No fue posible leer la imagen seleccionada.';
    } finally {
      _cancel = null;
      uploading = null;
      progress = null;
      photoStatus = PhotoStatus.idle;
      await picker.discard(photo);
      notifyListeners();
    }
    return confirmed;
  }

  void cancelUpload() => _cancel?.cancel();

  /// Toma la foto confirmada por el servidor; si la respuesta no la incluye,
  /// consulta el perfil. Si tampoco aparece, no finge un éxito.
  Future<bool> _applyServerPhoto(Map<String, dynamic> response) async {
    var url = UserProfile.fromResponse(response)?.photoUrl;
    if (url == null) {
      try {
        final json = await auth.authenticatedRequest('GET', '/auth/me');
        url = UserProfile.fromResponse(json)?.photoUrl;
      } on ApiException {
        // Se informa más abajo que no se pudo confirmar la foto.
      }
    }
    if (url == null) {
      photoNotice =
          'El servidor recibió la imagen, pero no devolvió la nueva foto. '
          'Actualiza el perfil para comprobarlo.';
      return false;
    }
    profile = (profile ?? const UserProfile()).copyWith(photoUrl: url);
    photoRevision++;
    photoNotice = 'Foto de perfil actualizada.';
    photoNoticeIsSuccess = true;
    return true;
  }

  String _uploadMessage(ApiException e) => switch (e.statusCode) {
    413 => 'La imagen es demasiado grande. Elige una más liviana.',
    415 =>
      'El servidor no acepta ese formato de imagen. '
          'Prueba con otra (por ejemplo, JPG o PNG).',
    _ => e.message,
  };

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancel?.cancel();
    super.dispose();
  }
}
