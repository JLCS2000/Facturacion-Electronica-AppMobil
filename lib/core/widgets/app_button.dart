import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary }

/// Botón compartido para acciones de la aplicación.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? colors.onPrimary
                  : colors.primary,
            ),
          )
        else if (icon case final icon?)
          Icon(icon, size: 18),
        if (isLoading || icon != null) const SizedBox(width: 8),
        Text(label),
      ],
    );

    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: variant == AppButtonVariant.secondary
          ? FilledButton.styleFrom(
              backgroundColor: colors.secondary,
              foregroundColor: colors.onSecondary,
            )
          : null,
      child: content,
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 48,
      child: button,
    );
  }
}
