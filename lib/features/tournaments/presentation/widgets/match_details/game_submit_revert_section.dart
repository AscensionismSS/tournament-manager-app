import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';

/// Aba dedicada para ações destrutivas de reversão no modo edição (SRP & Dumb UI).
class GameSubmitRevertSection extends StatelessWidget {
  final int lastGameNumber;
  final bool showUndoLastGame;
  final VoidCallback onUndoLastGame;
  final VoidCallback onRollbackSeries;
  final VoidCallback onCancel;

  const GameSubmitRevertSection({
    super.key,
    required this.lastGameNumber,
    this.showUndoLastGame = true,
    required this.onUndoLastGame,
    required this.onRollbackSeries,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showUndoLastGame) ...[
          _RevertActionCard(
            title: 'Desfazer Último Mapa',
            description:
                'Remove o Game #$lastGameNumber e reabre a série para novos envios.',
            icon: Icons.undo_rounded,
            accentColor: AppColors.dotaGoldLight,
            onTap: onUndoLastGame,
          ),
          const SizedBox(height: 12),
        ],
        _RevertActionCard(
          title: 'Reverter Série Completa',
          description:
              'Apaga todos os mapas registrados e retorna o placar para 0 x 0.',
          icon: Icons.restart_alt_rounded,
          accentColor: AppColors.feedbackError,
          onTap: onRollbackSeries,
        ),
        const Spacer(),
        AppCancelButton(
          label: 'FECHAR',
          onPressed: onCancel,
        ),
      ],
    );
  }
}

class _RevertActionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _RevertActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        hoverColor: accentColor.withValues(alpha: 0.08),
        child: AppCard(
          backgroundOpacity: 0.65,
          borderColor: accentColor.withValues(alpha: 0.45),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(icon, size: 20, color: accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: accentColor.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
