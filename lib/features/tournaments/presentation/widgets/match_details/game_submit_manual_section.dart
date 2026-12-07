import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/game_duration_input_formatter.dart';
import '../../../../../core/utils/tournament_input_rules.dart';
import '../../../models/match_series_summary_dto.dart';

/// Seção de lançamento manual dentro de [GameSubmitResultDialog] (SRP).
/// Ordem: Aplicar W.O. -> First Pick -> Duração -> Abates.
/// A seleção da equipe vencedora fica unificada no placar interativo do topo.
/// Quando W.O. está ativo, mantém o mesmo tamanho visual e bloqueia os campos abaixo.
class GameSubmitManualSection extends StatelessWidget {
  final MatchSeriesSummaryDto series;
  final GlobalKey<FormState> formKey;
  final String? selectedFirstPickTeamId;
  final bool isWalkover;
  final bool isEditing;
  final String? teamAName;
  final String? teamBName;
  final TextEditingController durationController;
  final TextEditingController teamAKillsController;
  final TextEditingController teamBKillsController;
  final ValueChanged<String?> onSelectFirstPick;
  final ValueChanged<bool> onToggleWalkover;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const GameSubmitManualSection({
    super.key,
    required this.series,
    required this.formKey,
    required this.selectedFirstPickTeamId,
    required this.isWalkover,
    this.isEditing = false,
    this.teamAName,
    this.teamBName,
    required this.durationController,
    required this.teamAKillsController,
    required this.teamBKillsController,
    required this.onSelectFirstPick,
    required this.onToggleWalkover,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final teamA = teamAName ?? series.displayTeamA;
    final teamB = teamBName ?? series.displayTeamB;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Aplicar W.O. (primeiro item, bloqueia os campos numéricos/FP abaixo)
          _buildWalkoverToggle(),
          const SizedBox(height: 12),

          // 2. First Pick, Duração e Abates (bloqueados visualmente em W.O., sem encolher)
          IgnorePointer(
            ignoring: isWalkover,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: isWalkover ? 0.35 : 1.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'FIRST PICK (OPCIONAL)',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFpChoiceButton(
                          label: teamA,
                          teamId: series.teamAId,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildFpChoiceButton(
                          label: teamB,
                          teamId: series.teamBId,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildFpChoiceButton(
                          label: 'Nenhum',
                          teamId: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppInput(
                    controller: durationController,
                    enabled: !isWalkover,
                    labelText: 'Duração (MM:SS ou H:MM:SS)',
                    hintText: 'Ex: 35:40 ou 1:05:30',
                    prefixIcon: Icons.timer_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [
                      GameDurationInputFormatter(),
                    ],
                    validator: isWalkover
                        ? null
                        : TournamentInputRules.validateGameDuration,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppInput(
                          controller: teamAKillsController,
                          enabled: !isWalkover,
                          labelText: 'Abates $teamA',
                          hintText: '0',
                          prefixIcon: Icons.sports_score_rounded,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: isWalkover
                              ? null
                              : TournamentInputRules.validateGameKills,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppInput(
                          controller: teamBKillsController,
                          enabled: !isWalkover,
                          labelText: 'Abates $teamB',
                          hintText: '0',
                          prefixIcon: Icons.sports_score_rounded,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: isWalkover
                              ? null
                              : TournamentInputRules.validateGameKills,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),

          // 3. Rodapé de Ações
          Row(
            children: [
              Expanded(
                child: AppCancelButton(onPressed: onCancel),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppConfirmButton(
                  label: isWalkover
                      ? 'CONFIRMAR W.O.'
                      : (isEditing ? 'SALVAR ALTERAÇÕES' : 'REGISTRAR RESULTADO'),
                  icon: isWalkover
                      ? Icons.flag_rounded
                      : Icons.check_circle_outline_rounded,
                  backgroundColor: isWalkover
                      ? AppColors.feedbackError
                      : AppColors.primary,
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalkoverToggle() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onToggleWalkover(!isWalkover),
        borderRadius: BorderRadius.circular(18),
        child: AppCard(
          backgroundOpacity: isWalkover ? 0.9 : 0.55,
          borderColor: isWalkover
              ? AppColors.feedbackWarning.withValues(alpha: 0.70)
              : AppColors.border.withValues(alpha: 0.75),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.flag_rounded,
                size: 16,
                color: isWalkover
                    ? AppColors.feedbackWarning
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Aplicar W.O.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isWalkover
                            ? AppColors.dotaGoldLight
                            : Colors.white,
                      ),
                    ),
                    const Text(
                      'Vitória por ausência ou desistência',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isWalkover,
                onChanged: onToggleWalkover,
                activeThumbColor: AppColors.feedbackWarning,
                activeTrackColor:
                    AppColors.feedbackWarning.withValues(alpha: 0.35),
                inactiveThumbColor: AppColors.textSecondary,
                inactiveTrackColor: AppColors.surfaceHighlight,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFpChoiceButton({
    required String label,
    required String? teamId,
  }) {
    final isSelected = selectedFirstPickTeamId == teamId;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelectFirstPick(teamId),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryNeon.withValues(alpha: 0.15)
                : AppColors.canvasSurface.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryNeon
                  : AppColors.border.withValues(alpha: 0.5),
              width: 0.8,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.primaryNeon
                    : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
