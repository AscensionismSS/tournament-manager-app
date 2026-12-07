import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';

/// Aba de envio automático via arquivo `.dem` do Dota 2 (SRP & Dumb UI).
class GameSubmitReplaySection extends StatelessWidget {
  final VoidCallback onPickReplay;
  final bool isEditing;

  const GameSubmitReplaySection({
    super.key,
    required this.onPickReplay,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: AppCard(
            backgroundOpacity: 0.65,
            borderColor: AppColors.dotaGold.withValues(alpha: 0.45),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.dotaGold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.dotaGold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.upload_file_rounded,
                    size: 26,
                    color: AppColors.dotaGoldLight,
                  ),
                ),
                const SizedBox(height: 12),
                AppBadge.pill(
                  label: isEditing ? 'REPROCESSAR' : 'RECOMENDADO',
                  customColor: AppColors.dotaGoldLight,
                  height: 22,
                  fontSize: 10,
                ),
                const SizedBox(height: 12),
                Text(
                  isEditing
                      ? 'Substituir por Replay (.dem)'
                      : 'Replay do Dota 2 (.dem)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEditing
                      ? 'Envie um novo arquivo .dem para reprocessar e substituir as estatísticas deste mapa.'
                      : 'Envie o arquivo .dem da partida para preencher vencedor, duração e estatísticas automaticamente.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppButton(
          text: 'SELECIONAR ARQUIVO .DEM',
          icon: Icons.folder_open_rounded,
          size: AppButtonSize.medium,
          variant: AppButtonVariant.primary,
          onPressed: onPickReplay,
        ),
      ],
    );
  }
}
