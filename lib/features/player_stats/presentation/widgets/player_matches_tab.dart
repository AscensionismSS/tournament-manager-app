import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/player_matches_dto.dart';
import '../../models/player_profile_summary_dto.dart';
import '../../models/player_stats_dto.dart';
import 'player_match_history_row_card.dart';
import 'player_matches_pagination_bar.dart';

/// Histórico de Partidas Paginado (5 por página) com Filtros proporcionais,
/// cabeçalho alinhado (Herói | KDA | Duração) e cards com faixa V/D lateral completa e banner de fundo.
class PlayerMatchesTab extends StatelessWidget {
  final PlayerMatchesPageDto? matchesPage;
  final List<PlayerTournamentOptionDto> availableTournaments;
  final List<PlayerHeroPoolItemDto> heroPool;
  final String? selectedTournamentId;
  final int? selectedHeroId;
  final String selectedResult;
  final bool includeWalkovers;
  final bool includeManual;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<String?> onTournamentChanged;
  final ValueChanged<int?> onHeroChanged;
  final ValueChanged<String> onResultChanged;
  final ValueChanged<bool> onIncludeWalkoversChanged;
  final ValueChanged<bool> onIncludeManualChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<({String matchSeriesId, int gameNumber, String tournamentName})>
      onOpenMatch;
  final VoidCallback onRetry;

  const PlayerMatchesTab({
    super.key,
    required this.matchesPage,
    required this.availableTournaments,
    required this.heroPool,
    required this.selectedTournamentId,
    required this.selectedHeroId,
    required this.selectedResult,
    required this.includeWalkovers,
    required this.includeManual,
    required this.isLoading,
    required this.errorMessage,
    required this.onTournamentChanged,
    required this.onHeroChanged,
    required this.onResultChanged,
    required this.onIncludeWalkoversChanged,
    required this.onIncludeManualChanged,
    required this.onClearFilters,
    required this.onPageChanged,
    required this.onOpenMatch,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = selectedTournamentId != null ||
        selectedHeroId != null ||
        selectedResult != 'all' ||
        includeWalkovers ||
        includeManual;
    final totalCount = matchesPage?.totalCount ?? 0;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final header = AppSectionHeader(
                title: 'HISTÓRICO DE PARTIDAS',
                countLabel: '$totalCount ${totalCount == 1 ? 'jogo' : 'jogos'}',
              );
              final toggles = Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _OptionToggleButton(
                    label: 'Exibir W.O.',
                    active: includeWalkovers,
                    onTap: () => onIncludeWalkoversChanged(!includeWalkovers),
                  ),
                  _OptionToggleButton(
                    label: 'Exibir Manual',
                    active: includeManual,
                    onTap: () => onIncludeManualChanged(!includeManual),
                  ),
                ],
              );

              if (constraints.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 10),
                    toggles,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 12),
                  toggles,
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // 1. Filtros proporcionais: 2x2 abaixo de 560px e linha única acima de 560px
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 560) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildTournamentSelect()),
                        const SizedBox(width: 8),
                        Expanded(child: _buildHeroSelect()),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildResultSelect()),
                        const SizedBox(width: 8),
                        AppFilterClearButton(
                          hasActiveFilters: hasActiveFilters,
                          onClear: onClearFilters,
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 3, child: _buildTournamentSelect()),
                  const SizedBox(width: 8),
                  Expanded(flex: 3, child: _buildHeroSelect()),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _buildResultSelect()),
                  const SizedBox(width: 8),
                  AppFilterClearButton(
                    hasActiveFilters: hasActiveFilters,
                    onClear: onClearFilters,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),

          // 3. Cabeçalho alinhado 1:1 com as colunas dos cards (Herói | KDA | Duração)
          const _MatchesColumnHeader(),
          const SizedBox(height: 6),

          // 4. Área dos 5 cards de partida + Paginação
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildTournamentSelect() {
    return AppSelectBox<String?>(
      value: selectedTournamentId,
      placeholder: 'Torneios',
      prefixIcon: Icons.emoji_events_outlined,
      isFiltered: selectedTournamentId != null,
      options: [
        const AppSelectOption<String?>(
          value: null,
          label: 'Torneios',
        ),
        ...availableTournaments.map(
          (t) => AppSelectOption<String?>(
            value: t.tournamentId,
            label: t.tournamentName,
          ),
        ),
      ],
      onChanged: onTournamentChanged,
    );
  }

  Widget _buildHeroSelect() {
    return AppSelectBox<int?>(
      value: selectedHeroId,
      placeholder: 'Heróis',
      prefixIcon: Icons.shield_outlined,
      isFiltered: selectedHeroId != null,
      options: [
        const AppSelectOption<int?>(
          value: null,
          label: 'Heróis',
        ),
        ...heroPool.map(
          (h) => AppSelectOption<int?>(
            value: h.heroId,
            label: h.displayName,
          ),
        ),
      ],
      onChanged: onHeroChanged,
    );
  }

  Widget _buildResultSelect() {
    return AppSelectBox<String>(
      value: selectedResult,
      placeholder: 'Resultado',
      prefixIcon: Icons.filter_list_rounded,
      isFiltered: selectedResult != 'all',
      options: const [
        AppSelectOption<String>(value: 'all', label: 'Resultado'),
        AppSelectOption<String>(value: 'win', label: 'Vitórias'),
        AppSelectOption<String>(value: 'loss', label: 'Derrotas'),
      ],
      onChanged: (val) => onResultChanged(val ?? 'all'),
    );
  }

  Widget _buildBody() {
    if (errorMessage != null && matchesPage == null) {
      return SizedBox(
        height: 380,
        child: Center(
          child: AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao Carregar Histórico',
            message: errorMessage!,
            actionLabel: 'Tentar Novamente',
            onActionPressed: onRetry,
          ),
        ),
      );
    }

    final items = matchesPage?.items ?? const <PlayerMatchHistoryItemDto>[];
    const int slotCount = 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Opacity(
          opacity: isLoading ? 0.65 : 1.0,
          child: Column(
            children: List.generate(slotCount, (index) {
              if (index < items.length) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: PlayerMatchHistoryRowCard(
                    item: item,
                    onTap: () => onOpenMatch((
                      matchSeriesId: item.matchSeriesId,
                      gameNumber: item.gameNumber,
                      tournamentName: item.tournamentName,
                    )),
                  ),
                );
              }
              return const Padding(
                padding: EdgeInsets.only(bottom: 9),
                child: _MatchHistoryEmptyCard(),
              );
            }),
          ),
        ),
        const SizedBox(height: 6),
        PlayerMatchesPaginationBar(
          page: (matchesPage?.totalPages ?? 0) == 0
              ? 0
              : (matchesPage?.page ?? 1),
          totalPages: matchesPage?.totalPages ?? 0,
          itemsCount: items.length,
          totalCount: matchesPage?.totalCount ?? 0,
          isLoading: isLoading,
          onPageChanged: onPageChanged,
        ),
      ],
    );
  }
}

class _MatchesColumnHeader extends StatelessWidget {
  const _MatchesColumnHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.7,
      color: AppColors.textSecondary,
    );

    return const Row(
      children: [
        SizedBox(width: 34),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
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
                    'DURAÇÃO',
                    textAlign: TextAlign.right,
                    style: style,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionToggleButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _OptionToggleButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.dotaGold : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppColors.dotaGold.withValues(alpha: 0.14)
              : AppColors.canvasSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? AppColors.dotaGold.withValues(alpha: 0.65)
                : AppColors.border.withValues(alpha: 0.7),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.dotaGoldLight : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchHistoryEmptyCard extends StatelessWidget {
  const _MatchHistoryEmptyCard();

  @override
  Widget build(BuildContext context) {
    final dimText = AppColors.textSecondary.withValues(alpha: 0.45);
    final dimSub = AppColors.textSecondary.withValues(alpha: 0.35);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.35),
        ),
      ),
      child: SizedBox(
        height: 63,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Faixa lateral V/D placeholder ocupando toda a altura
            Container(
              width: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.65),
                border: Border(
                  right: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.35),
                  ),
                ),
              ),
              child: Text(
                '-',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: dimText,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppColors.border.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Icon(
                              Icons.sports_esports_outlined,
                              size: 16,
                              color: dimText,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Sem partida',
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
                        '-- / -- / --',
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
                      child: Text(
                        '--:--',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: dimSub,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
