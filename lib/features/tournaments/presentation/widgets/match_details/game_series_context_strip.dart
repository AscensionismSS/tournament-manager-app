import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../../models/match_series_summary_dto.dart';
import '../../../models/tournament_team_dto.dart';

/// Faixa compacta e centralizada de contexto da série (`Time A  1 - 0  Time B`).
/// Na aba `Replay (.dem)`, permanece somente leitura.
/// Na aba `Manual / W.O.`, funciona como seletor clicável do vencedor do mapa
/// com destaque em Ouro Aegis e prévia do placar resultante (`0 - 0 -> 1 - 0`).
class GameSeriesContextStrip extends StatelessWidget {
  final MatchSeriesSummaryDto series;
  final List<TournamentTeamDto>? tournamentTeams;
  final bool isSelectable;
  final bool isWinnerLocked;
  final String? selectedWinnerTeamId;
  final String? originalWinnerTeamId;
  final ValueChanged<String?>? onSelectWinner;

  const GameSeriesContextStrip({
    super.key,
    required this.series,
    this.tournamentTeams,
    this.isSelectable = false,
    this.isWinnerLocked = false,
    this.selectedWinnerTeamId,
    this.originalWinnerTeamId,
    this.onSelectWinner,
  });

  (int, int) _computePreviewScore() {
    final baseA = series.scoreTeamA;
    final baseB = series.scoreTeamB;

    if (!isSelectable ||
        selectedWinnerTeamId == null ||
        selectedWinnerTeamId!.isEmpty) {
      return (baseA, baseB);
    }

    final original = originalWinnerTeamId;
    if (original != null && original.isNotEmpty) {
      if (selectedWinnerTeamId == original) {
        return (baseA, baseB);
      }
      if (original == series.teamAId &&
          selectedWinnerTeamId == series.teamBId) {
        return ((baseA - 1).clamp(0, 99), baseB + 1);
      }
      if (original == series.teamBId &&
          selectedWinnerTeamId == series.teamAId) {
        return (baseA + 1, (baseB - 1).clamp(0, 99));
      }
      return (baseA, baseB);
    }

    if (selectedWinnerTeamId == series.teamAId) {
      return (baseA + 1, baseB);
    }
    if (selectedWinnerTeamId == series.teamBId) {
      return (baseA, baseB + 1);
    }
    return (baseA, baseB);
  }

  @override
  Widget build(BuildContext context) {
    final teamAName = series.resolveTeamDisplayName(
      series.teamAId,
      series.displayTeamA,
      tournamentTeams: tournamentTeams,
    );
    final teamBName = series.resolveTeamDisplayName(
      series.teamBId,
      series.displayTeamB,
      tournamentTeams: tournamentTeams,
    );

    final bool canInteract = isSelectable && !isWinnerLocked;
    final (previewA, previewB) = _computePreviewScore();
    final hasPreviewChange = canInteract &&
        (previewA != series.scoreTeamA || previewB != series.scoreTeamB);
    final displayedScore = canInteract
        ? '$previewA - $previewB'
        : '${series.scoreTeamA} - ${series.scoreTeamB}';

    final isTeamASelected = isSelectable &&
        series.teamAId != null &&
        selectedWinnerTeamId == series.teamAId;
    final isTeamBSelected = isSelectable &&
        series.teamBId != null &&
        selectedWinnerTeamId == series.teamBId;

    final String headerLabel = isSelectable
        ? (isWinnerLocked
            ? 'VENCEDOR TRAVADO — DESFAÇA OS MAPAS SEGUINTES'
            : 'TOQUE NO TIME VENCEDOR DO MAPA')
        : 'PLACAR ATUAL DA SÉRIE';

    final Color headerColor = isSelectable
        ? (isWinnerLocked
            ? AppColors.textSecondary
            : AppColors.dotaGoldLight.withValues(alpha: 0.85))
        : AppColors.textSecondary.withValues(alpha: 0.8);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.75),
          width: 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            headerLabel,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: headerColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _TeamSelectorSlot(
                  teamName: teamAName,
                  alignRight: true,
                  isSelectable: canInteract && series.teamAId != null,
                  isSelected: isTeamASelected,
                  onTap: canInteract && series.teamAId != null
                      ? () => onSelectWinner?.call(series.teamAId)
                      : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: Container(
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHighlight.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: hasPreviewChange
                            ? AppColors.dotaGold.withValues(alpha: 0.6)
                            : AppColors.borderHighlight.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Text(
                      displayedScore,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: hasPreviewChange
                            ? AppColors.dotaGoldLight
                            : Colors.white,
                        letterSpacing: 0.6,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _TeamSelectorSlot(
                  teamName: teamBName,
                  alignRight: false,
                  isSelectable: canInteract && series.teamBId != null,
                  isSelected: isTeamBSelected,
                  onTap: canInteract && series.teamBId != null
                      ? () => onSelectWinner?.call(series.teamBId)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamSelectorSlot extends StatelessWidget {
  final String teamName;
  final bool alignRight;
  final bool isSelectable;
  final bool isSelected;
  final VoidCallback? onTap;

  const _TeamSelectorSlot({
    required this.teamName,
    required this.alignRight,
    required this.isSelectable,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? AppColors.dotaGold
        : (isSelectable
            ? AppColors.border.withValues(alpha: 0.7)
            : Colors.transparent);

    final backgroundColor = isSelected
        ? AppColors.dotaGold.withValues(alpha: 0.16)
        : (isSelectable
            ? AppColors.surfaceHighlight.withValues(alpha: 0.35)
            : Colors.transparent);

    final avatar = AppAvatar(
      name: teamName,
      radius: 12,
      backgroundColor: AppColors.canvasSurface,
      borderColor: isSelected
          ? AppColors.dotaGold
          : AppColors.border.withValues(alpha: 0.85),
    );

    final nameText = Flexible(
      child: Text(
        teamName,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w800,
          color: isSelected
              ? AppColors.dotaGoldLight
              : (isSelectable ? AppColors.textPrimary : Colors.white),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    final trophyIcon = AnimatedOpacity(
      duration: const Duration(milliseconds: 140),
      opacity: isSelected ? 1.0 : 0.0,
      child: const Icon(
        Icons.emoji_events_rounded,
        size: 12,
        color: AppColors.dotaGoldLight,
      ),
    );

    final children = alignRight
        ? <Widget>[
            trophyIcon,
            const SizedBox(width: 4),
            nameText,
            const SizedBox(width: 7),
            avatar,
          ]
        : <Widget>[
            avatar,
            const SizedBox(width: 7),
            nameText,
            const SizedBox(width: 4),
            trophyIcon,
          ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: isSelectable
            ? AppColors.dotaGold.withValues(alpha: 0.08)
            : Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}
