import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/player_matches_dto.dart';
import '../../models/player_stats_dto.dart';
import 'player_matches_tab.dart';

/// Visão principal em 2 colunas (60% Histórico de Partidas à esquerda | 40% Top 3 Heróis + Recordes Pessoais à direita).
class PlayerOverviewTab extends StatelessWidget {
  final PlayerStatsDto stats;
  final PlayerMatchesPageDto? matchesPage;
  final String? selectedTournamentId;
  final int? selectedHeroId;
  final String selectedResult;
  final bool includeWalkovers;
  final bool includeManual;
  final bool isLoadingMatches;
  final String? matchesError;
  final ValueChanged<String?> onTournamentChanged;
  final ValueChanged<int?> onHeroChanged;
  final ValueChanged<String> onResultChanged;
  final ValueChanged<bool> onIncludeWalkoversChanged;
  final ValueChanged<bool> onIncludeManualChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<({String matchSeriesId, int gameNumber, String tournamentName})>
      onOpenMatch;
  final VoidCallback onRetryMatches;

  const PlayerOverviewTab({
    super.key,
    required this.stats,
    required this.matchesPage,
    required this.selectedTournamentId,
    required this.selectedHeroId,
    required this.selectedResult,
    required this.includeWalkovers,
    required this.includeManual,
    required this.isLoadingMatches,
    required this.matchesError,
    required this.onTournamentChanged,
    required this.onHeroChanged,
    required this.onResultChanged,
    required this.onIncludeWalkoversChanged,
    required this.onIncludeManualChanged,
    required this.onClearFilters,
    required this.onPageChanged,
    required this.onOpenMatch,
    required this.onRetryMatches,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    final matchesColumn = PlayerMatchesTab(
      matchesPage: matchesPage,
      availableTournaments: stats.availableTournaments,
      heroPool: stats.heroPool,
      selectedTournamentId: selectedTournamentId,
      selectedHeroId: selectedHeroId,
      selectedResult: selectedResult,
      includeWalkovers: includeWalkovers,
      includeManual: includeManual,
      isLoading: isLoadingMatches,
      errorMessage: matchesError,
      onTournamentChanged: onTournamentChanged,
      onHeroChanged: onHeroChanged,
      onResultChanged: onResultChanged,
      onIncludeWalkoversChanged: onIncludeWalkoversChanged,
      onIncludeManualChanged: onIncludeManualChanged,
      onClearFilters: onClearFilters,
      onPageChanged: onPageChanged,
      onOpenMatch: onOpenMatch,
      onRetry: onRetryMatches,
    );

    final sideColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroPoolCard(
          topHeroes: stats.heroPool.take(3).toList(),
          selectedHeroId: selectedHeroId,
          onHeroSelected: (heroId) =>
              onHeroChanged(selectedHeroId == heroId ? null : heroId),
        ),
        const SizedBox(height: 19),
        _PersonalRecordsCard(
          records: stats.personalRecords,
          onOpenMatch: onOpenMatch,
        ),
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 6, child: matchesColumn),
          const SizedBox(width: 16),
          Expanded(flex: 4, child: sideColumn),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        matchesColumn,
        const SizedBox(height: 19),
        sideColumn,
      ],
    );
  }
}

class _HeroPoolCard extends StatelessWidget {
  final List<PlayerHeroPoolItemDto> topHeroes;
  final int? selectedHeroId;
  final ValueChanged<int> onHeroSelected;

  const _HeroPoolCard({
    required this.topHeroes,
    required this.selectedHeroId,
    required this.onHeroSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(
            title: 'TOP 3 HERÓIS MAIS JOGADOS',
          ),
          const SizedBox(height: 12),
          const _HeroPoolHeader(),
          const SizedBox(height: 6),
          Column(
            children: List.generate(3, (index) {
              if (index < topHeroes.length) {
                final hero = topHeroes[index];
                final isSelected = selectedHeroId == hero.heroId;
                return _buildFilledHeroSlot(hero, isSelected);
              }
              return _buildEmptyHeroSlot(index + 1);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilledHeroSlot(PlayerHeroPoolItemDto hero, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => onHeroSelected(hero.heroId),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.14)
                : AppColors.canvasSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryNeon.withValues(alpha: 0.7)
                  : AppColors.border.withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            children: [
              // Coluna HERÓI
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: hero.horizontalAsset != null
                          ? Image.asset(
                              hero.horizontalAsset!,
                              width: 54,
                              height: 30,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _heroPlaceholderIcon(),
                            )
                          : _heroPlaceholderIcon(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        hero.displayName,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Coluna KDA
              Expanded(
                flex: 2,
                child: Text(
                  hero.formattedKda,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // Coluna WINRATE
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      hero.formattedWinRate,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: hero.winRate >= 50
                            ? AppColors.feedbackSuccess
                            : AppColors.feedbackError,
                      ),
                    ),
                    Text(
                      hero.formattedRecord,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyHeroSlot(int rank) {
    final dimText = AppColors.textSecondary.withValues(alpha: 0.50);
    final dimSub = AppColors.textSecondary.withValues(alpha: 0.35);

    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '#$rank',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: dimText,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Nenhum herói',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: dimText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '--',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: dimText,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '--%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: dimText,
                  ),
                ),
                Text(
                  '--V - --D',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: dimSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroPlaceholderIcon() {
    return Container(
      width: 54,
      height: 30,
      alignment: Alignment.center,
      color: AppColors.surface,
      child: const Icon(
        Icons.shield_rounded,
        size: 18,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _HeroPoolHeader extends StatelessWidget {
  const _HeroPoolHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.7,
      color: AppColors.textSecondary,
    );

    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text('HERÓI', style: style),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'KDA',
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'WINRATE',
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalRecordsCard extends StatelessWidget {
  final PlayerPersonalRecordsDto records;
  final ValueChanged<({String matchSeriesId, int gameNumber, String tournamentName})>
      onOpenMatch;

  const _PersonalRecordsCard({
    required this.records,
    required this.onOpenMatch,
  });

  @override
  Widget build(BuildContext context) {
    final slots = records.allRecordSlots;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(
            title: 'RECORDES PESSOAIS',
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 380 ? 2 : 1;
              const spacing = 8.0;
              const runSpacing = 9.0;
              final itemWidth = (w - (spacing * (cols - 1))) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: runSpacing,
                children: slots.map((slot) {
                  final entry = slot.entry;
                  return SizedBox(
                    width: itemWidth,
                    child: entry == null
                        ? _buildEmptyRecordSlot(slot.label)
                        : _buildFilledRecordSlot(
                            label: slot.label,
                            entry: entry,
                            isDuration: slot.isDuration,
                          ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilledRecordSlot({
    required String label,
    required PlayerRecordEntryDto entry,
    required bool isDuration,
  }) {
    final valueLabel =
        isDuration ? entry.formattedDuration : entry.value.toString();

    return InkWell(
      onTap: () => onOpenMatch((
        matchSeriesId: entry.matchSeriesId,
        gameNumber: entry.gameNumber,
        tournamentName: entry.tournamentName,
      )),
      borderRadius: BorderRadius.circular(8),
      child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.canvasSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: entry.heroHorizontalAsset != null
                    ? Image.asset(
                        entry.heroHorizontalAsset!,
                        width: 44,
                        height: 25,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _recordPlaceholderIcon(),
                      )
                    : _recordPlaceholderIcon(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.heroDisplayName,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          valueLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.dotaGold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildEmptyRecordSlot(String label) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          _recordPlaceholderIcon(dimmed: true),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary.withValues(alpha: 0.65),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Nenhum herói',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary.withValues(alpha: 0.40),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            '--',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordPlaceholderIcon({bool dimmed = false}) {
    return Container(
      width: 44,
      height: 25,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.border.withValues(alpha: dimmed ? 0.4 : 0.6),
        ),
      ),
      child: Icon(
        Icons.star_outline_rounded,
        size: 14,
        color: AppColors.textSecondary.withValues(alpha: dimmed ? 0.45 : 0.7),
      ),
    );
  }
}
