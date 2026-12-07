import 'package:flutter/material.dart';
import '../../../../../core/theme/theme.dart';
import '../../../models/match_game_summary_dto.dart';
import 'series_hero_slot.dart';

/// Coluna de Picks (5 heróis + moeda FP) e Bans (7 heróis) de uma equipe na linha do mapa.
class SeriesTeamPicksBansColumn extends StatelessWidget {
  final List<int> pickHeroIds;
  final List<int> banHeroIds;
  final bool isWinner;
  final bool hasPlayed;
  final bool isWalkover;
  final bool isFp;
  final bool isTeamA;
  final double pickSize;
  final double banSize;

  const SeriesTeamPicksBansColumn({
    super.key,
    required this.pickHeroIds,
    required this.banHeroIds,
    required this.isWinner,
    required this.hasPlayed,
    this.isWalkover = false,
    required this.isFp,
    required this.isTeamA,
    required this.pickSize,
    required this.banSize,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = isTeamA ? Alignment.centerLeft : Alignment.centerRight;
    final bool hasDraftDetails = pickHeroIds.isNotEmpty || banHeroIds.isNotEmpty;

    if (hasPlayed && (isWalkover || !hasDraftDetails)) {
      final Color labelColor = isWalkover
          ? (isWinner
              ? AppColors.dotaGoldLight.withValues(alpha: 0.85)
              : AppColors.textSecondary.withValues(alpha: 0.45))
          : AppColors.textSecondary.withValues(alpha: 0.65);

      return SizedBox(
        height: pickSize + 3.5 + banSize,
        child: Row(
          children: [
            if (isTeamA) ...[
              _FirstPickCoinBadge(isFp: !isWalkover && isFp),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Container(
                height: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.canvasSurface.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isWalkover && isWinner
                        ? AppColors.dotaGold.withValues(alpha: 0.35)
                        : AppColors.border.withValues(alpha: 0.45),
                    width: 0.8,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isWalkover
                            ? Icons.flag_rounded
                            : Icons.edit_note_rounded,
                        size: isWalkover ? 12.5 : 13.5,
                        color: labelColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isWalkover ? 'W.O.' : 'RESULTADO MANUAL',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: labelColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!isTeamA) ...[
              const SizedBox(width: 6),
              _FirstPickCoinBadge(isFp: !isWalkover && isFp),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: alignment,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignment,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isTeamA) ...[
                  _FirstPickCoinBadge(isFp: isFp),
                  const SizedBox(width: 3),
                ],
                ...List.generate(5, (index) {
                  final bool hasHero = index < pickHeroIds.length;
                  final int? heroId = hasHero ? pickHeroIds[index] : null;

                  return Padding(
                    padding: EdgeInsets.only(right: index < 4 ? 1.5 : 0),
                    child: hasHero && hasPlayed
                        ? SeriesHeroSlot(
                            heroId: heroId,
                            isWinner: isWinner,
                            size: pickSize,
                          )
                        : SeriesHeroSlot.placeholder(size: pickSize),
                  );
                }),
                if (!isTeamA) ...[
                  const SizedBox(width: 3),
                  _FirstPickCoinBadge(isFp: isFp),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 3.5),
        Align(
          alignment: alignment,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignment,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(7, (index) {
                final heroId =
                    index < banHeroIds.length ? banHeroIds[index] : null;
                return Padding(
                  padding: EdgeInsets.only(right: index < 6 ? 1.0 : 0),
                  child: heroId != null
                      ? SeriesHeroSlot(
                          heroId: heroId,
                          isBan: true,
                          size: banSize,
                        )
                      : SeriesHeroSlot.banPlaceholder(size: banSize),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bloco central da linha do mapa exibindo Duração (MM:SS) e Placar de Abates (Kills).
class SeriesGameCenterScore extends StatelessWidget {
  final MatchGameSummaryDto? game;
  final bool hasPlayed;
  final bool isWalkover;
  final bool isTeamAWinner;
  final bool isTeamBWinner;

  const SeriesGameCenterScore({
    super.key,
    required this.game,
    required this.hasPlayed,
    required this.isWalkover,
    required this.isTeamAWinner,
    required this.isTeamBWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            game?.formattedDuration ?? '--:--',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isWalkover ? FontWeight.w800 : FontWeight.w700,
              color:
                  isWalkover ? AppColors.dotaGoldLight : AppColors.textSecondary,
              letterSpacing: isWalkover ? 0.4 : 0.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 3.5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    !hasPlayed || isWalkover ? '-' : '${game!.teamAKills}',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isTeamAWinner && !isWalkover
                          ? FontWeight.w900
                          : FontWeight.w700,
                      letterSpacing: 0.3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: isTeamAWinner && !isWalkover
                          ? AppColors.dotaGoldLight
                          : (hasPlayed
                              ? AppColors.textSecondary.withValues(alpha: 0.55)
                              : AppColors.textSecondary.withValues(alpha: 0.35)),
                    ),
                  ),
                ),
                SizedBox(
                  width: 8,
                  child: Text(
                    '-',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: hasPlayed
                          ? AppColors.textSecondary.withValues(alpha: 0.6)
                          : AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    !hasPlayed || isWalkover ? '-' : '${game!.teamBKills}',
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isTeamBWinner && !isWalkover
                          ? FontWeight.w900
                          : FontWeight.w700,
                      letterSpacing: 0.3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: isTeamBWinner && !isWalkover
                          ? AppColors.dotaGoldLight
                          : (hasPlayed
                              ? AppColors.textSecondary.withValues(alpha: 0.55)
                              : AppColors.textSecondary.withValues(alpha: 0.35)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador fixo de 34px com coroa e selo 'W' ao lado do vencedor do mapa.
class SeriesGameWinnerIndicator extends StatelessWidget {
  final bool isWinner;
  final bool isLeft;

  static const double indicatorWidth = 34.0;

  const SeriesGameWinnerIndicator({
    super.key,
    required this.isWinner,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    if (!isWinner) {
      return const SizedBox(width: indicatorWidth);
    }

    final wBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 3.0,
        vertical: 1.5,
      ),
      decoration: BoxDecoration(
        color: AppColors.dotaGold.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(3.0),
        border: Border.all(
          color: AppColors.dotaGoldLight.withValues(alpha: 0.85),
          width: 0.85,
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: 11,
            color: AppColors.dotaGoldLight,
          ),
          SizedBox(width: 3.0),
          Text(
            'W',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              color: AppColors.dotaGoldLight,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );

    final verticalBar = Container(
      width: 2.0,
      height: 16.0,
      decoration: BoxDecoration(
        color: AppColors.dotaGold,
        borderRadius: BorderRadius.circular(1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.dotaGold.withValues(alpha: 0.45),
            blurRadius: 3,
          ),
        ],
      ),
    );

    return SizedBox(
      width: indicatorWidth,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment:
              isLeft ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: isLeft
              ? [wBadge, const SizedBox(width: 3.0), verticalBar]
              : [verticalBar, const SizedBox(width: 3.0), wBadge],
        ),
      ),
    );
  }
}

class _FirstPickCoinBadge extends StatelessWidget {
  final bool isFp;

  const _FirstPickCoinBadge({required this.isFp});

  @override
  Widget build(BuildContext context) {
    if (!isFp) {
      return const SizedBox(width: 20, height: 20);
    }

    return Tooltip(
      message: 'First Pick (Primeira Escolha no Draft)',
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.35, -0.4),
            radius: 0.95,
            colors: [
              AppColors.dotaGoldLight,
              AppColors.dotaGold,
            ],
          ),
          border: Border.all(
            color: AppColors.dotaGoldLight,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.dotaGold.withValues(alpha: 0.50),
              blurRadius: 5,
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.background.withValues(alpha: 0.25),
              width: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

