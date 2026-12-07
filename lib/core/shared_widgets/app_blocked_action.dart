import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// Ícone informativo (ⓘ) padronizado para explicar o motivo de bloqueio de um botão/ação.
class AppBlockedInfoIcon extends StatelessWidget {
  final String message;

  const AppBlockedInfoIcon({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.borderHighlight,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      textStyle: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        height: 1.35,
      ),
      child: const MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Padding(
          padding: EdgeInsets.all(2.0),
          child: Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Wrapper padronizado para ações que podem estar bloqueadas por regras de estado ou segurança.
/// Mantém o botão visível (desabilitado) acompanhado do ícone ⓘ quando [blockedReason] != null.
class AppBlockedAction extends StatelessWidget {
  final Widget child;
  final String? blockedReason;

  const AppBlockedAction({
    super.key,
    required this.child,
    this.blockedReason,
  });

  @override
  Widget build(BuildContext context) {
    final reason = blockedReason?.trim();
    if (reason == null || reason.isEmpty) {
      return child;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(width: 6),
        AppBlockedInfoIcon(message: reason),
      ],
    );
  }
}
