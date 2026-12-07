import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/player_profile_summary_dto.dart';
import '../../models/player_stats_dto.dart';

/// Cabeçalho fixo do perfil do jogador (SRP & Dumb UI):
/// - Linha 1: AppBackButton à esquerda e atalho compacto de Títulos à direita.
/// - Card principal reutilizando AppPlayerCard oficial com resumo rápido à direita.
class PlayerProfileHeader extends StatelessWidget {
  final PlayerProfileSummaryDto profile;
  final PlayerOverviewSummaryDto summary;
  final PlayerStatsTab activeTab;
  final ValueChanged<PlayerStatsTab> onTabChanged;
  final bool isMe;

  const PlayerProfileHeader({
    super.key,
    required this.profile,
    required this.summary,
    required this.activeTab,
    required this.onTabChanged,
    this.isMe = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isVeryNarrow = screenWidth < 560;
    final isCompactStrip = screenWidth < 860;
    final isTitlesView = activeTab == PlayerStatsTab.titles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Linha de retorno e acesso rápido aos Títulos
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppBackButton(
              label: isTitlesView
                  ? 'VOLTAR PARA PERFIL'
                  : (context.canPop() ? 'VOLTAR' : 'VOLTAR PARA MEMBROS'),
              onPressed: () {
                if (isTitlesView) {
                  onTabChanged(PlayerStatsTab.overview);
                } else if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/members');
                }
              },
            ),
            if (!isTitlesView)
              AppButton(
                text: 'Títulos (${summary.titlesWon})',
                icon: Icons.emoji_events_rounded,
                size: AppButtonSize.small,
                variant: AppButtonVariant.secondary,
                onPressed: () => onTabChanged(PlayerStatsTab.titles),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Card Oficial do Jogador (AppPlayerCard) com resumo competitivo à direita
        SizedBox(
          height: 156,
          child: AppPlayerCard(
            nickname: profile.effectiveNickname,
            avatarUrl: profile.avatarUrl,
            rankDetail: profile.rankDetail,
            rankStars: profile.rankStars,
            leaderboardRank: profile.leaderboardRank,
            steamId: profile.dotaFriendId,
            openDotaUrl: profile.openDotaUrl,
            steamProfileUrl: profile.steamProfileUrl,
            twitchChannelUrl: profile.twitchChannelUrl,
            roles: profile.roles,
            preferredRole: profile.preferredRole,
            isMe: isMe,
            trailing: isVeryNarrow
                ? null
                : _PlayerQuickStatsStrip(
                    summary: summary,
                    compact: isCompactStrip,
                  ),
          ),
        ),

        if (isVeryNarrow) ...[
          const SizedBox(height: 10),
          _PlayerQuickStatsStrip(
            summary: summary,
            compact: true,
            expanded: true,
          ),
        ],
      ],
    );
  }
}

class _PlayerQuickStatsStrip extends StatelessWidget {
  final PlayerOverviewSummaryDto summary;
  final bool compact;
  final bool expanded;

  const _PlayerQuickStatsStrip({
    required this.summary,
    this.compact = false,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final cells = [
      _QuickStatCell(
        label: 'JOGOS',
        value: '${summary.totalGames}',
        color: AppColors.textPrimary,
        compact: compact,
      ),
      _QuickStatCell(
        label: 'V / D',
        value: summary.formattedRecord,
        color: AppColors.textPrimary,
        compact: compact,
      ),
      _QuickStatCell(
        label: 'WINRATE',
        value: summary.formattedWinRate,
        color: AppColors.dotaGold,
        compact: compact,
      ),
      _QuickStatCell(
        label: 'KDA',
        value: summary.formattedKda,
        color: AppColors.primaryNeon,
        compact: compact,
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.65),
        ),
      ),
      child: expanded
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: cells,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                cells[0],
                _verticalDivider(),
                cells[1],
                _verticalDivider(),
                cells[2],
                _verticalDivider(),
                cells[3],
              ],
            ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: compact ? 24 : 28,
      margin: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
      color: AppColors.border.withValues(alpha: 0.55),
    );
  }
}

class _QuickStatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool compact;

  const _QuickStatCell({
    required this.label,
    required this.value,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 8.5 : 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 13 : 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
