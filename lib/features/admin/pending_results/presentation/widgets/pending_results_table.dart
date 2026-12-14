import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../models/pending_replay_submission_dto.dart';

/// Tabela Desktop para moderação de Replays enviados por Capitães (SRP & Dumb UI).
class PendingResultsTable extends StatelessWidget {
  final List<PendingReplaySubmissionDto> submissions;
  final String? processingSubmissionId;
  final ValueChanged<PendingReplaySubmissionDto> onApprove;
  final ValueChanged<PendingReplaySubmissionDto> onReject;
  final ValueChanged<PendingReplaySubmissionDto>? onOpenTournament;

  const PendingResultsTable({
    super.key,
    required this.submissions,
    this.processingSubmissionId,
    required this.onApprove,
    required this.onReject,
    this.onOpenTournament,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tableWidth =
            constraints.maxWidth < 1040.0 ? 1040.0 : constraints.maxWidth;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    // Cabeçalho
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      color: AppColors.surfaceHighlight,
                      child: const Row(
                        children: [
                          SizedBox(
                            width: 220,
                            child: Text(
                              'TORNEIO & MAPA',
                              style: TextStyle(
                                fontFamily: 'Oswald',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'CONFRONTO & RESULTADO DO REPLAY',
                              style: TextStyle(
                                fontFamily: 'Oswald',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          SizedBox(
                            width: 140,
                            child: Text(
                              'ENVIADO EM',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Oswald',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          SizedBox(
                            width: 115,
                            child: Text(
                              'STATUS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Oswald',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          SizedBox(
                            width: 295,
                            child: Text(
                              'AÇÕES',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: 'Oswald',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    // Linhas
                    for (int i = 0; i < submissions.length; i++) ...[
                      _PendingSubmissionRow(
                        item: submissions[i],
                        isProcessing:
                            processingSubmissionId == submissions[i].id,
                        onApprove: onApprove,
                        onReject: onReject,
                        onOpenTournament: onOpenTournament,
                      ),
                      if (i < submissions.length - 1)
                        const Divider(height: 1, color: AppColors.border),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PendingSubmissionRow extends StatelessWidget {
  final PendingReplaySubmissionDto item;
  final bool isProcessing;
  final ValueChanged<PendingReplaySubmissionDto> onApprove;
  final ValueChanged<PendingReplaySubmissionDto> onReject;
  final ValueChanged<PendingReplaySubmissionDto>? onOpenTournament;

  const _PendingSubmissionRow({
    required this.item,
    required this.isProcessing,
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Torneio & Mapa
          SizedBox(
            width: 220,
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
                            fontSize: 13.5,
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
                const SizedBox(height: 4),
                Text(
                  item.slotCode.isNotEmpty
                      ? '${item.slotCode} • ${item.gameLabel}'
                      : item.gameLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 2. Confronto & Resultado do Replay
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.matchupLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 13.5,
                          color: AppColors.dotaGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.winnerTeamName,
                          style: const TextStyle(
                            color: AppColors.dotaGoldLight,
                            fontSize: 12,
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
                if (item.isRejected && item.hasRejectionReason) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Motivo: ${item.rejectionReason!}',
                    style: const TextStyle(
                      color: AppColors.feedbackError,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 3. Enviado em
          SizedBox(
            width: 140,
            child: Text(
              item.formattedSubmittedAt,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // 4. Status
          SizedBox(
            width: 115,
            child: Center(
              child: AppBadge.pill(
                label: item.statusLabel,
                variant: _badgeVariant,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // 5. Ações
          SizedBox(
            width: 295,
            child: item.isPending
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        text: 'RECUSAR',
                        icon: Icons.close_rounded,
                        variant: AppButtonVariant.danger,
                        size: AppButtonSize.small,
                        isLoading: isProcessing,
                        onPressed: isProcessing ? null : () => onReject(item),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        text: 'APROVAR',
                        icon: Icons.check_rounded,
                        variant: AppButtonVariant.primary,
                        customColor: AppColors.dotaGold,
                        size: AppButtonSize.small,
                        isLoading: isProcessing,
                        onPressed: isProcessing ? null : () => onApprove(item),
                      ),
                    ],
                  )
                : Text(
                    item.reviewedAtUtc != null
                        ? 'Revisado em ${item.formattedReviewedAt}'
                        : '-',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
