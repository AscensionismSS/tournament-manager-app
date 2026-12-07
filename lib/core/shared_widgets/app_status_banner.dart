import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// Banner contextual de status compartilhado do Design System (SRP & Dumb UI).
/// Garante altura mínima uniforme (`minHeight: 48px`) sem saltos de layout,
/// tipografia padronizada via [AppText] e suporte opcional a badge/ação à direita.
class AppStatusBanner extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String prefixLabel;
  final String? highlightText;
  final Color? highlightColor;
  final String message;
  final Widget? badge;
  final Widget? trailing;
  final double minHeight;

  const AppStatusBanner({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.prefixLabel,
    this.highlightText,
    this.highlightColor,
    required this.message,
    this.badge,
    this.trailing,
    this.minHeight = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppText.bodySmall.copyWith(
      color: AppColors.textPrimary.withValues(alpha: 0.88),
      height: 1.35,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.48),
            width: 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: accentColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: baseStyle,
                  children: [
                    TextSpan(
                      text: prefixLabel,
                      style: AppText.label.copyWith(
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (highlightText != null &&
                        highlightText!.trim().isNotEmpty)
                      TextSpan(
                        text: highlightText,
                        style: AppText.label.copyWith(
                          fontWeight: FontWeight.w800,
                          color: highlightColor ?? accentColor,
                        ),
                      ),
                    TextSpan(text: message),
                  ],
                ),
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 12),
              badge!,
            ],
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
