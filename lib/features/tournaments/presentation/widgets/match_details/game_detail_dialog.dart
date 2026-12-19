import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../draft/models/draft_team_dto.dart';
import '../../../controllers/matches_controller.dart';
import '../../../models/match_game_dto.dart';
import '../../../models/match_series_dto.dart';
import '../../../models/match_series_summary_dto.dart';
import '../../../models/tournament_team_dto.dart';
import 'game_detail_scoreboard.dart';
import 'game_player_stats_view.dart';

/// Modal orquestrador enxuto para exibição e navegação direta entre mapas de uma série (SRP & Dumb UI).
/// Delega a barra de navegação de topo, o placar do mapa e as tabelas de estatísticas para sub-widgets modulares.
class GameDetailDialog extends StatefulWidget {
  final MatchSeriesDto? series;
  final MatchSeriesSummaryDto? summarySeries;
  final String? matchSeriesId;
  final int initialGameNumber;
  final String? tournamentName;
  final List<DraftTeamDto>? draftTeams;
  final List<TournamentTeamDto>? tournamentTeams;

  const GameDetailDialog({
    super.key,
    this.series,
    this.summarySeries,
    this.matchSeriesId,
    this.initialGameNumber = 1,
    this.tournamentName,
    this.draftTeams,
    this.tournamentTeams,
  }) : assert(
          series != null ||
              summarySeries != null ||
              (matchSeriesId != null && matchSeriesId != ''),
        );

  /// Abre o modal diretamente para um mapa específico
  static Future<void> show(
    BuildContext context, {
    MatchSeriesDto? series,
    MatchSeriesSummaryDto? summarySeries,
    String? matchSeriesId,
    int initialGameNumber = 1,
    String? tournamentName,
    List<DraftTeamDto>? draftTeams,
    List<TournamentTeamDto>? tournamentTeams,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => GameDetailDialog(
        series: series,
        summarySeries: summarySeries,
        matchSeriesId: matchSeriesId,
        initialGameNumber: initialGameNumber,
        tournamentName: tournamentName,
        draftTeams: draftTeams,
        tournamentTeams: tournamentTeams,
      ),
    );
  }

  @override
  State<GameDetailDialog> createState() => _GameDetailDialogState();
}

class _GameDetailDialogState extends State<GameDetailDialog> {
  late int _currentGameNumber;
  MatchesController? _matchesController;

  @override
  void initState() {
    super.initState();
    if (widget.series != null) {
      _currentGameNumber = widget.initialGameNumber
          .clamp(1, widget.series!.maxUnlockedGameNumber);
    } else if (widget.summarySeries != null) {
      _currentGameNumber = widget.initialGameNumber
          .clamp(1, widget.summarySeries!.maxUnlockedGameNumber);
      _matchesController = MatchesController();
      _matchesController!.fetchSeries(widget.summarySeries!.id);
    } else {
      _currentGameNumber =
          widget.initialGameNumber < 1 ? 1 : widget.initialGameNumber;
      _matchesController = MatchesController();
      _matchesController!.fetchSeries(widget.matchSeriesId!);
    }
  }

  @override
  void dispose() {
    _matchesController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_matchesController == null) {
      return _buildWithSeries(context, widget.series!);
    }

    return ListenableBuilder(
      listenable: _matchesController!,
      builder: (context, _) {
        final loaded = _matchesController!.currentSeries;
        if (loaded != null) {
          return _buildWithSeries(context, loaded);
        }

        final summary = widget.summarySeries;
        final error = _matchesController!.errorMessage;
        return AppDialog(
          title: summary?.seriesDialogTitle ?? 'Detalhes da Partida',
          icon: Icons.analytics_outlined,
          iconColor: AppColors.dotaGold,
          maxWidth: 1080,
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: error != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.primaryNeon,
                          size: 36,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(
                      color: AppColors.dotaGold,
                    ),
            ),
          ),
          actions: [
            SizedBox(
              width: 170,
              child: AppButton(
                text: 'FECHAR DETALHES',
                icon: Icons.close_rounded,
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.medium,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWithSeries(BuildContext context, MatchSeriesDto series) {
    final maxUnlocked = series.maxUnlockedGameNumber;
    final safeGameNumber = _currentGameNumber.clamp(1, maxUnlocked);
    final totalGames = series.navigableGamesCount;
    final game = series.gameByNumber(safeGameNumber);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 700;
    final isCompactHeader = screenWidth < 860;

    final gameSelectBox = totalGames > 1
        ? AppSelectBox<int>(
            value: safeGameNumber,
            width: 112,
            height: 32,
            accentColor: AppColors.dotaGold,
            isHighlighted: true,
            options: [
              for (int i = 1; i <= maxUnlocked; i++)
                AppSelectOption<int>(
                  value: i,
                  label: 'Jogo $i',
                ),
            ],
            onChanged: (selected) {
              if (selected != null && selected <= maxUnlocked) {
                setState(() => _currentGameNumber = selected);
              }
            },
          )
        : null;

    final effectiveTournamentName =
        (widget.tournamentName ?? series.tournamentName)?.trim();
    final hasTournamentName =
        effectiveTournamentName != null && effectiveTournamentName.isNotEmpty;

    final tournamentBadge = hasTournamentName
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.dotaGold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.dotaGold.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 14.5,
                  color: AppColors.dotaGold,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    effectiveTournamentName.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: AppColors.dotaGoldLight,
                    ),
                  ),
                ),
              ],
            ),
          )
        : null;

    return AppDialog(
      maxWidth: isMobile ? (screenWidth * 0.95).clamp(340.0, 680.0) : 1060,
      contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      actionsPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      icon: Icons.sports_esports_rounded,
      iconColor: AppColors.dotaGold,
      title: series.seriesDialogTitle,
      titleBadge: gameSelectBox,
      centerHeader: (!isCompactHeader && tournamentBadge != null)
          ? Center(child: tournamentBadge)
          : null,
      trailingHeader: _SeriesStatusHeaderBadge(isCompleted: series.isCompleted),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isCompactHeader && tournamentBadge != null) ...[
            Center(child: tournamentBadge),
            const SizedBox(height: 8),
          ],
          if (game != null)
            _buildPlayedGameContent(game, series)
          else
            GamePendingStateCard(isSeriesCompleted: series.isSeriesDecided),
        ],
      ),
      actions: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.borderHighlight,
              width: 1.1,
            ),
          ),
          child: AppButton(
            text: 'FECHAR DETALHES',
            icon: Icons.close_rounded,
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.medium,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayedGameContent(MatchGameDto game, MatchSeriesDto series) {
    final nameTeamA = series.resolveTeamDisplayName(
      series.teamAId,
      series.displayTeamA,
      draftTeams: widget.draftTeams,
      tournamentTeams: widget.tournamentTeams,
    );
    final nameTeamB = series.resolveTeamDisplayName(
      series.teamBId,
      series.displayTeamB,
      draftTeams: widget.draftTeams,
      tournamentTeams: widget.tournamentTeams,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameScoreboardBanner(
          series: series,
          game: game,
          nameTeamA: nameTeamA,
          nameTeamB: nameTeamB,
        ),
        const SizedBox(height: 8),
        GamePlayerStatsView(
          game: game,
          series: series,
          draftTeams: widget.draftTeams,
          onClose: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _SeriesStatusHeaderBadge extends StatelessWidget {
  final bool isCompleted;

  const _SeriesStatusHeaderBadge({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isCompleted
              ? AppColors.dotaGold.withValues(alpha: 0.5)
              : AppColors.border,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.schedule_rounded,
            size: 12,
            color:
                isCompleted ? AppColors.dotaGoldLight : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            isCompleted ? 'FINALIZADO' : 'PENDENTE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: isCompleted
                  ? AppColors.dotaGoldLight
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
