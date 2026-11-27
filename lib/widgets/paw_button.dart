import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum PawButtonType { filled, outlined, text, danger, success }

class PawButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PawButtonType type;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;
  final double fontSize;

  const PawButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = PawButtonType.filled,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 52,
    this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    Color bgColor;
    Color fgColor;
    Color borderColor;

    switch (type) {
      case PawButtonType.filled:
        bgColor = enabled ? AppColors.primary : AppColors.primary.withValues(alpha: 0.4);
        fgColor = Colors.white;
        borderColor = Colors.transparent;
        break;
      case PawButtonType.outlined:
        bgColor = Colors.transparent;
        fgColor = enabled ? AppColors.primary : AppColors.textLight;
        borderColor = enabled ? AppColors.primary : AppColors.textLight;
        break;
      case PawButtonType.text:
        bgColor = Colors.transparent;
        fgColor = enabled ? AppColors.primary : AppColors.textLight;
        borderColor = Colors.transparent;
        break;
      case PawButtonType.danger:
        bgColor = enabled ? AppColors.danger : AppColors.danger.withValues(alpha: 0.4);
        fgColor = Colors.white;
        borderColor = Colors.transparent;
        break;
      case PawButtonType.success:
        bgColor = enabled ? AppColors.success : AppColors.success.withValues(alpha: 0.4);
        fgColor = Colors.white;
        borderColor = Colors.transparent;
        break;
    }

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: enabled ? onPressed : null,
          splashColor: fgColor.withValues(alpha: 0.15),
          highlightColor: fgColor.withValues(alpha: 0.08),
          hoverColor: fgColor.withValues(alpha: 0.05),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: borderColor == Colors.transparent
                  ? null
                  : Border.all(color: borderColor, width: 2),
              boxShadow: type == PawButtonType.filled && enabled ? AppShadows.button : null,
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: fgColor, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: fgColor,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// Tombol ikon bulat (untuk header, card, dll)
class PawIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? background;
  final double size;

  const PawIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.background,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textDark;
    final bg = background ?? Colors.white;

    return Material(
      color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        splashColor: c.withValues(alpha: 0.15),
        highlightColor: c.withValues(alpha: 0.08),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: c, size: size * 0.5),
        ),
      ),
    );
  }
}

// Chip / Tag (untuk kategori, status)
class PawChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const PawChip({
    super.key,
    required this.label,
    this.icon,
    required this.color,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? Colors.white : color),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}