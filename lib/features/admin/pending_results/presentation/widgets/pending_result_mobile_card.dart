import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../models/pending_replay_submission_dto.dart';

/// Card Mobile para moderação de Replays enviados por Capitães usando [AppCard].
class PendingResultMobileCard extends StatelessWidget {
  final PendingReplaySubmissionDto item;
  final bool isProcessing;
  final ValueChanged<PendingReplaySubmissionDto> onApprove;
  final ValueChanged<PendingReplaySubmissionDto> onReject;
  final ValueChanged<PendingReplaySubmissionDto>? onOpenTournament;

  const PendingResultMobileCard({
    super.key,
    required this.item,
    this.isProcessing = false,
    required this.onApprove,
    required this.onReject,
    this.onOpenTournament,
  });

  AppBadgeVariant get _badgeVariant {
    if (item.isApproved) return AppBadgeVariant.success;
    if (item.isRejected) return AppBadgeVariant.error;
    return AppBadgeVariant.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Topo: Torneio + Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: onOpenTournament != null
                            ? () => onOpenTournament!(item)
                            : null,
                        borderRadius: BorderRadius.circular(4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                item.tournamentName,
                                style: const TextStyle(
                                  color: AppColors.dotaGoldLight,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (onOpenTournament != null) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 13,
                                color: AppColors.dotaGold,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.slotCode.isNotEmpty
                            ? '${item.slotCode} • ${item.gameLabel}'
                            : item.gameLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppBadge.pill(
                  label: item.statusLabel,
                  variant: _badgeVariant,
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: AppDivider.subtle(),
            ),

            // Confronto & Vencedor
            Text(
              item.matchupLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 14,
                      color: AppColors.dotaGold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.winnerTeamName,
                      style: const TextStyle(
                        color: AppColors.dotaGoldLight,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Abates: ${item.killsScoreLabel}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Duração: ${item.formattedDuration}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Match ${item.dotaMatchLabel}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Enviado em ${item.formattedSubmittedAt}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),

            if (item.isRejected && item.hasRejectionReason) ...[
              const SizedBox(height: 6),
              Text(
                'Motivo: ${item.rejectionReason!}',
                style: const TextStyle(
                  color: AppColors.feedbackError,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            if (item.isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'RECUSAR',
                      icon: Icons.close_rounded,
                      variant: AppButtonVariant.danger,
                      size: AppButtonSize.small,
                      isLoading: isProcessing,
                      onPressed: isProcessing ? null : () => onReject(item),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      text: 'APROVAR',
                      icon: Icons.check_rounded,
                      variant: AppButtonVariant.primary,
                      customColor: AppColors.dotaGold,
                      size: AppButtonSize.small,
                      isLoading: isProcessing,
                      onPressed: isProcessing ? null : () => onApprove(item),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
