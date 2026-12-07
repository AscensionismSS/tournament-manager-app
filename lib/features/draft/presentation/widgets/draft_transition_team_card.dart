import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/draft_player_dto.dart';
import '../../models/draft_team_dto.dart';

/// Card de apresentação de uma equipe consolidada durante a transição de
/// conclusão do Draft (SRP & Dumb UI).
class DraftTransitionTeamCard extends StatelessWidget {
  final DraftTeamDto team;
  final Animation<double> progressAnimation;

  const DraftTransitionTeamCard({
    super.key,
    required this.team,
    required this.progressAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: AppColors.dotaGold.withValues(alpha: 0.5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          _buildRosterList(),
          _buildProgressBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: AppColors.dotaGold.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.dotaGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.dotaGold.withValues(alpha: 0.5),
              ),
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: AppColors.dotaGold,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.h3.copyWith(
                    color: AppColors.onBackground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  '${team.starters.length} Titulares'
                  '${team.reserves.isNotEmpty ? ' • ${team.reserves.length} Reserva(s)' : ''}',
                  style: AppText.bodySmall.copyWith(color: AppColors.onSurface),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              'PICK #${team.displayPickOrder}',
              style: AppText.badgeText(
                color: AppColors.primaryNeon,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRosterList() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...team.starters.map(
            (player) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _TransitionPlayerRow(
                player: player,
                isCaptain: player.id == team.captainId,
                isReserve: false,
              ),
            ),
          ),
          if (team.reserves.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'RESERVAS',
              style: AppText.caption.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            ...team.reserves.map(
              (player) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _TransitionPlayerRow(
                  player: player,
                  isCaptain: false,
                  isReserve: true,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: progressAnimation,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(12),
          ),
          child: LinearProgressIndicator(
            value: progressAnimation.value,
            minHeight: 4,
            backgroundColor: AppColors.surfaceHighlight,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.dotaGold,
            ),
          ),
        );
      },
    );
  }
}

class _TransitionPlayerRow extends StatelessWidget {
  final DraftPlayerDto player;
  final bool isCaptain;
  final bool isReserve;

  const _TransitionPlayerRow({
    required this.player,
    required this.isCaptain,
    required this.isReserve,
  });

  @override
  Widget build(BuildContext context) {
    final roleKey = player.preferredRole ??
        (player.roles.isNotEmpty ? player.roles.first : null);
    final roleType = DotaRoleType.fromKey(roleKey);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isCaptain
            ? AppColors.dotaGold.withValues(alpha: 0.08)
            : AppColors.canvasSurface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCaptain
              ? AppColors.dotaGold.withValues(alpha: 0.45)
              : AppColors.border.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          AppAvatar(
            name: player.name,
            imageUrl: player.avatarUrl,
            radius: 16,
            borderColor: isCaptain ? AppColors.dotaGold : AppColors.border,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyMedium.copyWith(
                      color: AppColors.onBackground,
                      fontWeight: isCaptain ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                if (isCaptain) ...[
                  const SizedBox(width: 8),
                  _buildTag('CAPITÃO', AppColors.dotaGoldLight,
                      AppColors.dotaGold.withValues(alpha: 0.18)),
                ] else if (isReserve) ...[
                  const SizedBox(width: 8),
                  _buildTag('RESERVA', AppColors.onSurface,
                      AppColors.surfaceHighlight),
                ],
              ],
            ),
          ),
          if (roleType != null) ...[
            const SizedBox(width: 8),
            DotaRoleIcon(role: roleType, size: 19),
          ],
          if (player.rankTier != null && player.rankTier! > 0) ...[
            const SizedBox(width: 8),
            DotaRankMedal(
              rankTier: player.rankTier.toString(),
              rankStars: player.rankStars,
              size: 24,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppText.badgeText(color: textColor, fontSize: 10),
      ),
    );
  }
}
