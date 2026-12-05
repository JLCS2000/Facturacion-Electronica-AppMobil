import 'dart:io';

import 'package:flutter/material.dart';

import '../domain/picked_photo.dart';

/// Avatar del usuario: foto confirmada por el servidor, vista previa local
/// mientras sube, o iniciales cuando no hay foto.
class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({
    required this.initials,
    this.photoUrl,
    this.headers,
    this.localPreview,
    this.revision = 0,
    this.radius = 40,
    super.key,
  });

  final String initials;
  final Uri? photoUrl;
  final Map<String, String>? headers;
  final PickedPhoto? localPreview;
  final int revision;
  final double radius;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  @override
  void didUpdateWidget(ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final url = widget.photoUrl;
    // Una foto nueva puede conservar la misma URL: se descarta la imagen en
    // caché para no seguir mostrando la anterior.
    if (url != null && oldWidget.revision != widget.revision) {
      NetworkImage(url.toString()).evict();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final size = widget.radius * 2;
    final fallback = Center(
      child: Text(
        widget.initials,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final preview = widget.localPreview;
    final url = widget.photoUrl;
    final Widget image;
    if (preview != null) {
      image = Image.file(
        File(preview.path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (url != null) {
      image = Image.network(
        url.toString(),
        headers: widget.headers,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
      );
    } else {
      image = fallback;
    }
    return Semantics(
      label: 'Foto de perfil',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primaryContainer,
          border: Border.all(color: colors.surfaceContainer, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: image,
      ),
    );
  }
}
