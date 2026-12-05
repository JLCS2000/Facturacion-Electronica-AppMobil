import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/media/photo_picker.dart';
import '../../../core/media/picked_photo.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../data/invoice_attachments_controller.dart';
import '../domain/invoice_attachment.dart';
import '../domain/invoice_summary.dart';

class InvoiceAttachmentsPage extends StatefulWidget {
  const InvoiceAttachmentsPage({
    required this.auth,
    required this.invoice,
    super.key,
  });

  final AuthController auth;
  final InvoiceSummary invoice;

  @override
  State<InvoiceAttachmentsPage> createState() => _InvoiceAttachmentsPageState();
}

class _InvoiceAttachmentsPageState extends State<InvoiceAttachmentsPage> {
  late final InvoiceAttachmentsController controller =
      InvoiceAttachmentsController(
        auth: widget.auth,
        invoiceId: widget.invoice.id,
      );

  @override
  void initState() {
    super.initState();
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _pick(PhotoSource source) async {
    final result = await controller.pick(source);
    if (!mounted) return;
    switch (result) {
      case PhotoPicked(:final photo):
        await _preview(photo);
      case PhotoPickCancelled():
        break;
      case PhotoPickFailed(:final failure, :final isPermission)
          when isPermission:
        final alternative = await _permissionDialog(failure);
        if (alternative != null && mounted) await _pick(alternative);
      case PhotoPickFailed():
        break;
    }
  }

  Future<void> _preview(PickedPhoto photo) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vista previa del adjunto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: Image.file(
                File(photo.path),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Text(photo.fileName),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Adjuntar foto'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (accepted == true) {
      await controller.upload(photo, description: 'Foto de factura');
    } else {
      await controller.picker.discard(photo);
    }
  }

  Future<PhotoSource?> _permissionDialog(PhotoPickFailure failure) {
    final camera = failure == PhotoPickFailure.cameraPermissionDenied;
    return showDialog<PhotoSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(camera ? 'Permiso de cámara' : 'Acceso a fotos'),
        content: Text(
          camera
              ? 'Permite el acceso a la cámara en los ajustes del teléfono o elige una imagen de la galería.'
              : 'Permite el acceso a las fotos en los ajustes del teléfono o toma una fotografía.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              camera ? PhotoSource.gallery : PhotoSource.camera,
            ),
            child: Text(camera ? 'Elegir de la galería' : 'Tomar foto'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.invoice.ncf ?? 'Factura ${widget.invoice.id}'),
    ),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading && controller.attachments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Fotos de esta factura',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Factura ${widget.invoice.ncf ?? widget.invoice.id}. '
                    'Máximo 5 adjuntos; cada imagen puede pesar hasta 6 MB.',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed:
                            controller.busy ||
                                controller.attachments.length >= 5
                            ? null
                            : () => _pick(PhotoSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Tomar foto'),
                      ),
                      OutlinedButton.icon(
                        onPressed:
                            controller.busy ||
                                controller.attachments.length >= 5
                            ? null
                            : () => _pick(PhotoSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Elegir de la galería'),
                      ),
                    ],
                  ),
                  if (controller.busy) ...[
                    const SizedBox(height: 12),
                    Text(
                      controller.status == AttachmentStatus.uploading
                          ? _progressText(controller.progress)
                          : 'Abriendo selector de imágenes…',
                    ),
                    if (controller.status == AttachmentStatus.uploading) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: controller.progress),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: controller.cancelUpload,
                          child: const Text('Cancelar subida'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (controller.photoError case final error?) ...[
              const SizedBox(height: 12),
              _Feedback(message: error, isError: true),
            ],
            if (controller.photoNotice case final notice?) ...[
              const SizedBox(height: 12),
              _Feedback(message: notice),
            ],
            if (controller.loadError case final error?) ...[
              const SizedBox(height: 12),
              _Feedback(message: error, isError: true),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: controller.load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (controller.attachments.isEmpty && controller.loadError == null)
              const Center(child: Text('Esta factura aún no tiene adjuntos.')),
            for (final attachment in controller.attachments) ...[
              _AttachmentCard(
                apiBaseUri: widget.auth.api.baseUri,
                attachment: attachment,
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    ),
  );

  String _progressText(double? progress) => progress == null
      ? 'Subiendo foto…'
      : 'Subiendo foto… ${(progress * 100).round()} %';
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({required this.apiBaseUri, required this.attachment});

  final Uri apiBaseUri;
  final InvoiceAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final parsed = Uri.tryParse(attachment.url);
    final uri = parsed == null ? null : apiBaseUri.resolveUri(parsed);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (uri != null && uri.scheme == 'https')
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                uri.toString(),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _ImageUnavailable(),
              ),
            )
          else
            const _ImageUnavailable(),
          const SizedBox(height: 8),
          Text(attachment.description ?? 'Foto adjunta'),
          Text(
            attachment.created ?? 'Categoría: ${attachment.category}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ImageUnavailable extends StatelessWidget {
  const _ImageUnavailable();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 160,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined),
          SizedBox(height: 8),
          Text('No se pudo mostrar esta imagen.'),
        ],
      ),
    ),
  );
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Text(
      message,
      style: TextStyle(
        color: isError ? Theme.of(context).colorScheme.error : null,
      ),
    ),
  );
}
