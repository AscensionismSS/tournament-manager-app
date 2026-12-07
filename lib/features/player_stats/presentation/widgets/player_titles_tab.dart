import 'package:flutter/material.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/player_titles_dto.dart';

/// Aba 2: Títulos Conquistados e Histórico em Torneios do Jogador.
class PlayerTitlesTab extends StatelessWidget {
  final PlayerTitlesDto? titlesData;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  const PlayerTitlesTab({
    super.key,
    required this.titlesData,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && titlesData == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(
          child: AppLoadingState(message: 'Carregando títulos e torneios...'),
        ),
      );
    }

    if (errorMessage != null && titlesData == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao Carregar Títulos',
            message: errorMessage!,
            actionLabel: 'Tentar Novamente',
            onActionPressed: onRetry,
          ),
        ),
      );
    }

    final data = titlesData;
    if (data == null) return const SizedBox.shrink();

    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Resumo de Pódio
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _PodiumSummaryChip(
              icon: Icons.emoji_events_rounded,
              label: 'Títulos de Campeão',
              count: data.totalTitles,
              color: AppColors.dotaGold,
            ),
            _PodiumSummaryChip(
              icon: Icons.military_tech_rounded,
              label: 'Vice-Campeonatos',
              count: data.runnerUpCount,
              color: AppColors.textSecondary,
            ),
            _PodiumSummaryChip(
              icon: Icons.workspace_premium_rounded,
              label: 'Top 3',
              count: data.top3Count,
              color: AppColors.primaryNeon,
            ),
          ],
        ),

        const SizedBox(height: 20),

        // 2. Troféus de Campeão
        AppSectionHeader(
          title: 'TROFÉUS CONQUISTADOS',
          countLabel: '${data.titles.length}',
        ),
        const SizedBox(height: 12),
        if (data.titles.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Nenhum título de campeão conquistado ainda.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 3 : 1,
              mainAxisExtent: 124,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: data.titles.length,
            itemBuilder: (context, index) =>
                _TitleTrophyCard(entry: data.titles[index]),
          ),

        const SizedBox(height: 24),

        // 3. Histórico Completo de Torneios
        AppSectionHeader(
          title: 'HISTÓRICO DE TORNEIOS',
          countLabel: '${data.tournamentsHistory.length} participações',
        ),
        const SizedBox(height: 12),
        if (data.tournamentsHistory.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Nenhuma participação em torneios registrada.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          Column(
            children: data.tournamentsHistory.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TournamentHistoryCard(item: item),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _PodiumSummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _PodiumSummaryChip({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TitleTrophyCard extends StatelessWidget {
  final PlayerTitleEntryDto entry;

  const _TitleTrophyCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final resolvedBanner = ApiEndpoints.resolveMediaUrl(entry.bannerUrl);

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 64,
              height: 64,
              color: AppColors.canvasSurface,
              child: resolvedBanner != null
                  ? Image.network(
                      resolvedBanner,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.dotaGold,
                        size: 32,
                      ),
                    )
                  : const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.dotaGold,
                      size: 32,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  entry.tournamentName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dotaGold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Time: ${entry.teamName}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    AppBadge(
                      label: entry.roleInTeam,
                      variant: AppBadgeVariant.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.formattedAwardedAt,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TournamentHistoryCard extends StatelessWidget {
  final PlayerTournamentHistoryItemDto item;

  const _TournamentHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final placementColor = item.isChampion
        ? AppColors.dotaGold
        : (item.isRunnerUp || item.isTop3)
            ? AppColors.primaryNeon
            : AppColors.textSecondary;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.tournamentName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${item.teamName} • ${item.roleInTeam} • ${item.formattedDate}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppBadge(
                label: item.placementLabel,
                customColor: placementColor,
              ),
              Text(
                item.formattedRecord,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'KDA ${item.formattedKda}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dotaGoldLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
