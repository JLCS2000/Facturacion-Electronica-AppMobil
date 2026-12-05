import 'dart:io';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../auth/data/auth_controller.dart';
import '../data/photo_picker.dart';
import '../data/profile_controller.dart';
import '../domain/picked_photo.dart';
import 'profile_avatar.dart';

/// Perfil del usuario con cambio de foto (cámara o galería).
class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.auth, this.controller, super.key});
  final AuthController auth;

  /// Solo para pruebas; si es `null` la pantalla crea y libera el suyo.
  final ProfileController? controller;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    controller = widget.controller ?? ProfileController(auth: widget.auth);
    widget.auth.addListener(_onSessionChanged);
    if (_ownsController) {
      controller.load();
      _recoverLostPhoto();
    }
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onSessionChanged);
    // Cancela una subida en curso al salir (lo hace dispose del controlador).
    if (_ownsController) controller.dispose();
    super.dispose();
  }

  /// Un 401 limpia la sesión: esta ruta debe salir y dejar ver el acceso.
  void _onSessionChanged() {
    if (!widget.auth.signedIn && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _recoverLostPhoto() async {
    final photo = await controller.recoverLostPhoto();
    if (photo != null && mounted) await _confirmAndUpload(photo);
  }

  Future<void> _changePhoto() async {
    if (controller.busy) return;
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _SourceSheet(),
    );
    if (source == null || !mounted) return;
    await _pickFrom(source);
  }

  Future<void> _pickFrom(PhotoSource source) async {
    final result = await controller.pick(source);
    if (!mounted) return;
    switch (result) {
      case PhotoPicked(:final photo):
        await _confirmAndUpload(photo);
      case PhotoPickCancelled():
        break; // Cancelar es normal: no se muestra ningún error.
      case PhotoPickFailed(:final failure, :final isPermission)
          when isPermission:
        final alternative = await _showPermissionDialog(failure);
        if (alternative != null && mounted) await _pickFrom(alternative);
      case PhotoPickFailed():
        break; // El controlador ya dejó el mensaje en pantalla.
    }
  }

  Future<void> _confirmAndUpload(PickedPhoto photo) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (_) => _PreviewDialog(photo: photo),
    );
    if (accepted != true) {
      await controller.picker.discard(photo);
      return;
    }
    await controller.upload(photo);
  }

  Future<PhotoSource?> _showPermissionDialog(PhotoPickFailure failure) {
    final camera = failure == PhotoPickFailure.cameraPermissionDenied;
    return showDialog<PhotoSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(camera ? 'Permiso de cámara necesario' : 'Acceso a fotos'),
        content: Text(
          camera
              ? 'FACe usa la cámara solo para tomar tu foto de perfil. '
                    'Puedes permitirla en Ajustes del teléfono > Aplicaciones > '
                    'FACe > Permisos, o elegir una imagen de la galería.'
              : 'FACe necesita acceder a tus fotos solo para que elijas la '
                    'imagen de perfil. Puedes permitirlo en Ajustes del '
                    'teléfono o tomar una foto con la cámara.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              ctx,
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
    appBar: AppBar(title: const Text('Perfil')),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading && controller.profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.profile == null) {
          return _LoadError(
            message: controller.loadError ?? 'No se pudo cargar el perfil.',
            onRetry: controller.load,
          );
        }
        return _ProfileContent(
          controller: controller,
          apiBaseUri: widget.auth.api.baseUri,
          onChangePhoto: _changePhoto,
        );
      },
    ),
  );
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.controller,
    required this.apiBaseUri,
    required this.onChangePhoto,
  });
  final ProfileController controller;
  final Uri apiBaseUri;
  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile!;
    final textTheme = Theme.of(context).textTheme;
    final photoUrl = profile.photoUrl;
    final parsed = photoUrl == null || photoUrl.trim().isEmpty
        ? null
        : Uri.tryParse(photoUrl);
    final resolved = parsed == null ? null : apiBaseUri.resolveUri(parsed);
    final url =
        resolved != null &&
            resolved.scheme == 'https' &&
            resolved.host.isNotEmpty
        ? resolved
        : null;
    final uploading = controller.photoStatus == PhotoStatus.uploading;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ProfileAvatar(
                    initials: profile.initials,
                    photoUrl: url,
                    localPreview: controller.uploading,
                    revision: controller.photoRevision,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (profile.email case final email?)
                          Text(email, style: textTheme.bodyMedium),
                        if (profile.enrollment case final enrollment?)
                          Text(
                            'Matrícula $enrollment',
                            style: textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Cambiar foto',
                icon: Icons.photo_camera_outlined,
                isLoading: controller.photoStatus == PhotoStatus.picking,
                onPressed: controller.busy ? null : onChangePhoto,
              ),
              if (url == null && !uploading) ...[
                const SizedBox(height: 12),
                Text(
                  'Aún no tienes foto de perfil.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (uploading) ...[
          const SizedBox(height: 16),
          _UploadProgress(
            progress: controller.progress,
            onCancel: controller.cancelUpload,
          ),
        ],
        if (controller.photoError case final error?) ...[
          const SizedBox(height: 16),
          _Message(
            text: error,
            tone: AppStatusTone.error,
            badge: 'Error',
            icon: Icons.error_outline,
          ),
        ],
        if (controller.photoNotice case final notice?) ...[
          const SizedBox(height: 16),
          _Message(
            text: notice,
            tone: controller.photoNoticeIsSuccess
                ? AppStatusTone.success
                : AppStatusTone.warning,
            badge: controller.photoNoticeIsSuccess ? 'Listo' : 'Aviso',
            icon: controller.photoNoticeIsSuccess
                ? Icons.check_circle_outline
                : Icons.info_outline,
          ),
        ],
      ],
    );
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Cambiar foto de perfil',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Tomar foto'),
          subtitle: const Text('Usa la cámara solo para esta foto'),
          onTap: () => Navigator.pop(context, PhotoSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Elegir de la galería'),
          subtitle: const Text('Solo accede a la imagen que elijas'),
          onTap: () => Navigator.pop(context, PhotoSource.gallery),
        ),
      ],
    ),
  );
}

class _PreviewDialog extends StatelessWidget {
  const _PreviewDialog({required this.photo});
  final PickedPhoto photo;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Vista previa'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: SizedBox(
            width: 160,
            height: 160,
            child: Image.file(
              File(photo.path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Esta será tu nueva foto de perfil.'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Subir foto'),
      ),
    ],
  );
}

class _UploadProgress extends StatelessWidget {
  const _UploadProgress({required this.progress, required this.onCancel});
  final double? progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final percent = progress == null ? null : (progress! * 100).round();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            percent == null ? 'Subiendo foto…' : 'Subiendo foto… $percent %',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onCancel,
              child: const Text('Cancelar subida'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.tone,
    required this.badge,
    required this.icon,
  });
  final String text;
  final AppStatusTone tone;
  final String badge;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: switch (tone) {
              AppStatusTone.success => AppColors.success,
              AppStatusTone.warning => AppColors.warning,
              AppStatusTone.error => AppColors.error,
              AppStatusTone.neutral => AppColors.outline,
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppStatusBadge(label: badge, tone: tone),
                const SizedBox(height: 6),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            label: 'Reintentar',
            icon: Icons.refresh,
            fullWidth: false,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}
