import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/media/photo_picker.dart';
import '../../../core/media/picked_photo.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/invoice_attachment.dart';
import 'invoices_repository.dart';

enum AttachmentStatus { idle, picking, uploading }

class InvoiceAttachmentsController extends ChangeNotifier {
  InvoiceAttachmentsController({
    required this.auth,
    required this.invoiceId,
    PhotoPicker? picker,
    InvoicesRepository? repository,
  }) : picker = picker ?? ImagePickerPhotoPicker(maxSide: 1600),
       _repository = repository ?? InvoicesRepository(auth);

  final AuthController auth;
  final String invoiceId;
  final PhotoPicker picker;
  final InvoicesRepository _repository;

  List<InvoiceAttachment> attachments = const [];
  bool loading = true;
  String? loadError;
  String? photoError;
  String? photoNotice;
  double? progress;
  AttachmentStatus status = AttachmentStatus.idle;

  CancelToken? _cancel;
  bool _disposed = false;

  bool get busy => status != AttachmentStatus.idle;

  Future<void> load() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      attachments = await _repository.listAttachments(invoiceId);
    } on ApiException catch (error) {
      loadError = error.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<PhotoPickResult> pick(PhotoSource source) async {
    if (busy) return const PhotoPickCancelled();
    if (attachments.length >= 5) {
      photoError = 'Esta factura ya tiene el máximo de 5 adjuntos.';
      notifyListeners();
      return const PhotoPickCancelled();
    }
    status = AttachmentStatus.picking;
    photoError = null;
    photoNotice = null;
    notifyListeners();
    try {
      final result = await picker.pick(source);
      if (result is PhotoPickFailed) photoError = result.message;
      return result;
    } finally {
      status = AttachmentStatus.idle;
      notifyListeners();
    }
  }

  Future<bool> upload(PickedPhoto photo, {required String description}) async {
    if (busy || attachments.length >= 5) return false;
    status = AttachmentStatus.uploading;
    photoError = null;
    photoNotice = null;
    progress = null;
    final cancel = CancelToken();
    _cancel = cancel;
    notifyListeners();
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

      final saved = await _repository.uploadPhoto(
        invoiceId: invoiceId,
        filePath: photo.path,
        fileName: photo.fileName,
        mimeType: photo.mimeType,
        description: description.trim(),
        cancelToken: cancel,
        onSendProgress: (sent, total) {
          if (total > 0) {
            progress = sent / total;
            notifyListeners();
          }
        },
      );
      attachments = [saved, ...attachments];
      photoNotice = 'Foto adjuntada a la factura.';
      try {
        attachments = await _repository.listAttachments(invoiceId);
      } on ApiException {
        photoNotice =
            'La foto se guardó, pero no se pudo actualizar la lista. '
            'Vuelve a cargar los adjuntos.';
      }
      return true;
    } on ApiException catch (error) {
      if (error.isCancelled) {
        photoNotice = 'Subida cancelada.';
      } else {
        photoError = error.message;
      }
      return false;
    } on FileSystemException {
      photoError = 'No fue posible leer la imagen seleccionada.';
      return false;
    } finally {
      _cancel = null;
      progress = null;
      status = AttachmentStatus.idle;
      await picker.discard(photo);
      notifyListeners();
    }
  }

  void cancelUpload() => _cancel?.cancel();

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
