import 'package:flutter/material.dart';
import '../../../../../core/models/system_security_settings.dart';
import '../../../../../core/services/system_security_service.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/storage/token_storage.dart';
import '../../../../../core/theme/theme.dart';
import '../../../models/tournament_dto.dart';
import '../../../models/tournament_status.dart';
import '../../../../draft/models/draft_state_snapshot_dto.dart';

/// Bloco de Ações Rápidas e Menu de Gerenciamento do Cabeçalho de Torneios (SRP & Dumb UI).
class TournamentHeaderQuickActions extends StatelessWidget {
  final TournamentDto tournament;
  final DraftStateSnapshotDto? draftSnapshot;
  final bool canManage;
  final bool canAccessDraftRoom;
  final bool canAdvanceToPlayoffs;
  final bool hasStartedMatches;
  final bool showAdminActions;
  final bool showPlayerActions;
  final VoidCallback onRegisterAction;
  final VoidCallback? onOpenRegistrations;
  final VoidCallback onCloseRegistrations;
  final VoidCallback onStartTournament;
  final VoidCallback? onAdvanceToPlayoffs;
  final VoidCallback? onRevertToGroupStage;
  final VoidCallback? onDeleteTournament;
  final VoidCallback? onLockResults;
  final VoidCallback? onUnlockResults;

  const TournamentHeaderQuickActions({
    super.key,
    required this.tournament,
    this.draftSnapshot,
    required this.canManage,
    this.canAccessDraftRoom = false,
    required this.canAdvanceToPlayoffs,
    this.hasStartedMatches = false,
    this.showAdminActions = true,
    this.showPlayerActions = true,
    required this.onRegisterAction,
    this.onOpenRegistrations,
    required this.onCloseRegistrations,
    required this.onStartTournament,
    this.onAdvanceToPlayoffs,
    this.onRevertToGroupStage,
    this.onDeleteTournament,
    this.onLockResults,
    this.onUnlockResults,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOpen = tournament.isRegistrationOpen;
    final bool isDraftStatus = tournament.status == TournamentStatus.draft;
    final bool isDraftingStatus = tournament.status == TournamentStatus.drafting;
    final bool isCompletedStatus = tournament.status == TournamentStatus.completed;
    final bool canStart = canManage && tournament.canStartTournament;
    final int registeredCount =
        tournament.registeredPlayerCount ?? tournament.draftPlayerPool.length;
    final int minPlayersForDraft = tournament.effectiveMinRequiredPlayers;

    return ValueListenableBuilder<SystemSecuritySettings>(
      valueListenable: SystemSecurityService.instance.settingsNotifier,
      builder: (context, security, _) {
        final bool isRegLocked = security.isTournamentRegistrationLocked;
        final bool isDraftLocked = security.isDraftPicksLocked;

        // 1. Abrir / Reabrir Inscrições (Admin)
        String? reopenBlockedReason;
        if (isRegLocked) {
          reopenBlockedReason =
              'Alterações de inscrição estão bloqueadas pela administração.';
        } else if (isDraftingStatus &&
            draftSnapshot != null &&
            !draftSnapshot!.isSelectingCaptains) {
          reopenBlockedReason =
              'Não é possível reabrir as inscrições após avançar além da seleção de capitães.';
        }

        // 2. Encerrar Inscrições / Iniciar Draft (Admin)
        String? closeRegBlockedReason;
        final bool isDraftBelowMinimum = tournament.canStartDraft == false ||
            (tournament.canStartDraft == null &&
                minPlayersForDraft > 0 &&
                registeredCount < minPlayersForDraft);
        if (isDraftLocked) {
          closeRegBlockedReason =
              'O Draft está temporariamente bloqueado pela administração.';
        } else if (tournament.hasDraftSession && isDraftBelowMinimum) {
          closeRegBlockedReason = minPlayersForDraft > 0
              ? 'Necessário mínimo de $minPlayersForDraft jogadores inscritos ($registeredCount/$minPlayersForDraft).'
              : 'Número mínimo de jogadores inscritos ainda não atingido.';
        }

        // 3. Travar / Selar Campeonato (Admin após final)
        final String lockDetails =
            tournament.resultLockReason != null &&
                    tournament.resultLockReason!.trim().isNotEmpty
                ? '\nMotivo: ${tournament.resultLockReason!.trim()}'
                : '';
        final String? sealedBlockedReason = tournament.isResultSubmissionLocked
            ? 'Campeonato travado pela administração. Edições, replays, rollbacks e exclusão estão bloqueados.$lockDetails'
            : null;

        return Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // 1. Ações Administrativas (todas alinhadas em 36px de altura)
            if (canManage && showAdminActions) ...[
              if ((isDraftStatus || isDraftingStatus) &&
                  onOpenRegistrations != null)
                AppBlockedAction(
                  blockedReason: reopenBlockedReason,
                  child: AppButton(
                    text: isDraftStatus
                        ? 'ABRIR INSCRIÇÕES'
                        : 'REABRIR INSCRIÇÕES',
                    icon: Icons.lock_open_rounded,
                    size: AppButtonSize.small,
                    variant: isDraftStatus
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    onPressed: reopenBlockedReason != null
                        ? null
                        : onOpenRegistrations,
                  ),
                ),
              if (isOpen)
                AppBlockedAction(
                  blockedReason: closeRegBlockedReason,
                  child: AppButton(
                    text: tournament.hasDraftSession
                        ? 'INICIAR DRAFT'
                        : 'TRAVAR VAGAS',
                    icon: tournament.hasDraftSession
                        ? Icons.shuffle_rounded
                        : Icons.lock_outline_rounded,
                    size: AppButtonSize.small,
                    variant: tournament.hasDraftSession
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    onPressed:
                        closeRegBlockedReason != null ? null : onCloseRegistrations,
                  ),
                ),
              if (canStart)
                AppButton(
                  text: 'INICIAR CAMPEONATO',
                  icon: Icons.play_arrow_rounded,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.primary,
                  onPressed: onStartTournament,
                ),
              if (canAdvanceToPlayoffs && onAdvanceToPlayoffs != null)
                AppButton(
                  text: 'GERAR PLAYOFFS',
                  icon: Icons.emoji_events_rounded,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.primary,
                  onPressed: onAdvanceToPlayoffs,
                ),
              if (isCompletedStatus && onLockResults != null)
                AppBlockedAction(
                  blockedReason: sealedBlockedReason,
                  child: AppButton(
                    text: tournament.isResultSubmissionLocked
                        ? 'CAMPEONATO TRAVADO'
                        : 'TRAVAR CAMPEONATO',
                    icon: Icons.lock_rounded,
                    size: AppButtonSize.small,
                    variant: tournament.isResultSubmissionLocked
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.primary,
                    onPressed: tournament.isResultSubmissionLocked
                        ? null
                        : onLockResults,
                  ),
                ),
              PopupMenuButton<String>(
                      tooltip: 'Gerenciamento do Torneio',
                      padding: EdgeInsets.zero,
                      offset: const Offset(0, 42),
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.border, width: 1.0),
                      ),
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHighlight.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.borderHighlight.withValues(alpha: 0.90),
                            width: 1.0,
                          ),
                        ),
                        child: const Icon(
                          Icons.more_vert_rounded,
                          size: 18,
                          color: AppColors.onBackground,
                        ),
                      ),
                      onSelected: (value) {
                        if (value == 'lock_results' && onLockResults != null) {
                          onLockResults!();
                        } else if (value == 'unlock_results' &&
                            onUnlockResults != null) {
                          onUnlockResults!();
                        } else if (value == 'advance_playoffs' &&
                            onAdvanceToPlayoffs != null) {
                          onAdvanceToPlayoffs!();
                        } else if (value == 'revert_groups' &&
                            onRevertToGroupStage != null) {
                          onRevertToGroupStage!();
                        } else if (value == 'delete' &&
                            onDeleteTournament != null) {
                          onDeleteTournament!();
                        }
                      },
                      itemBuilder: (context) => [
                        if (tournament.status != TournamentStatus.canceled &&
                            tournament.status != TournamentStatus.completed) ...[
                          if (!tournament.isResultSubmissionLocked &&
                              onLockResults != null)
                            const PopupMenuItem(
                              value: 'lock_results',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lock_clock_rounded,
                                    size: 16,
                                    color: AppColors.feedbackWarning,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Travar Resultados',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.feedbackWarning,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (tournament.isResultSubmissionLocked &&
                              onUnlockResults != null)
                            const PopupMenuItem(
                              value: 'unlock_results',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lock_open_rounded,
                                    size: 16,
                                    color: AppColors.dotaGoldLight,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Destravar Resultados',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.dotaGoldLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        if (tournament.status == TournamentStatus.groupStage &&
                            onAdvanceToPlayoffs != null)
                          const PopupMenuItem(
                            value: 'advance_playoffs',
                            child: Row(
                              children: [
                                Icon(Icons.emoji_events_rounded,
                                    size: 16, color: AppColors.dotaGoldLight),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Gerar Playoffs',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dotaGoldLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (tournament.status == TournamentStatus.playoffs &&
                            onRevertToGroupStage != null)
                          const PopupMenuItem(
                            value: 'revert_groups',
                            child: Row(
                              children: [
                                Icon(Icons.undo_rounded,
                                    size: 16, color: AppColors.dotaGoldLight),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Reverter para Grupos',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dotaGoldLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (onDeleteTournament != null)
                          PopupMenuItem(
                            value: 'delete',
                            enabled: tournament.status !=
                                    TournamentStatus.completed &&
                                !tournament.isResultSubmissionLocked &&
                                !hasStartedMatches,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_forever_rounded,
                                  size: 16,
                                  color: (tournament.status ==
                                              TournamentStatus.completed ||
                                          tournament.isResultSubmissionLocked ||
                                          hasStartedMatches)
                                      ? AppColors.textSecondary
                                      : AppColors.feedbackError,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Excluir Torneio',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: (tournament.status ==
                                                  TournamentStatus.completed ||
                                              tournament
                                                  .isResultSubmissionLocked ||
                                              hasStartedMatches)
                                          ? AppColors.textSecondary
                                          : AppColors.feedbackError,
                                    ),
                                  ),
                                ),
                                if (tournament.status ==
                                        TournamentStatus.completed ||
                                    tournament.isResultSubmissionLocked ||
                                    hasStartedMatches) ...[
                                  const SizedBox(width: 6),
                                  AppBlockedInfoIcon(
                                    message: hasStartedMatches
                                        ? 'Não é possível excluir um torneio que já possui partidas iniciadas ou concluídas.'
                                        : 'Torneios concluídos ou com resultados travados não podem ser excluídos pela plataforma.',
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
              if (showPlayerActions &&
                  (isDraftStatus || isOpen || isDraftingStatus))
                Container(
                  width: 1,
                  height: 24,
                  color: AppColors.border.withValues(alpha: 0.75),
                ),
            ],

            // 2. Ações do Jogador (sempre ancoradas na extremidade direita, também em 36px)
            if (showPlayerActions &&
                (isDraftStatus || isOpen || isDraftingStatus))
              ValueListenableBuilder(
                valueListenable: TokenStorage.profileNotifier,
                builder: (context, profile, _) {
                  bool matchesUser(String id, String? externalUserId) =>
                      profile != null &&
                      (id == profile.userId ||
                          (externalUserId != null &&
                              profile.steamId != null &&
                              externalUserId == profile.steamId));

                  final isInPool = tournament.draftPlayerPool.any(
                    (p) => matchesUser(p.id, p.externalUserId),
                  );
                  final isInDraftTeams = draftSnapshot?.teams.any(
                        (t) =>
                            (t.captainId != null &&
                                matchesUser(t.captainId!, null)) ||
                            t.starters.any(
                              (p) => matchesUser(p.id, p.externalUserId),
                            ) ||
                            t.reserves.any(
                              (p) => matchesUser(p.id, p.externalUserId),
                            ),
                      ) ??
                      false;
                  final isAlreadyEnrolled = isInPool || isInDraftTeams;

                  String buttonText = 'INSCREVER EQUIPE';
                  IconData buttonIcon = Icons.how_to_reg_rounded;
                  AppButtonVariant buttonVariant = AppButtonVariant.primary;
                  Color? customButtonColor;
                  String? registerBlockedReason;

                  if (isAlreadyEnrolled) {
                    buttonVariant = AppButtonVariant.outline;
                    customButtonColor = AppColors.dotaGold;
                    if (isRegLocked) {
                      buttonText = 'INSCRITO NO DRAFT';
                      buttonIcon = Icons.check_circle_rounded;
                      registerBlockedReason =
                          'Alterações de inscrição estão bloqueadas pela administração.';
                    } else if (!isOpen) {
                      buttonText = 'INSCRITO NO DRAFT';
                      buttonIcon = Icons.check_circle_rounded;
                      registerBlockedReason =
                          'As inscrições foram encerradas e o Draft já iniciou. Solicite a um administrador caso precise sair.';
                    } else {
                      buttonText = 'SAIR DO DRAFT';
                      buttonIcon = Icons.person_remove_outlined;
                    }
                  } else {
                    if (isRegLocked) {
                      buttonText = 'INSCRIÇÕES TRAVADAS';
                      buttonIcon = Icons.lock_outline_rounded;
                      registerBlockedReason =
                          'Inscrições temporariamente bloqueadas pela administração.';
                    } else {
                      if (tournament.hasDraftSession) {
                        buttonText = 'INSCREVER-SE';
                      }
                      if (!isOpen) {
                        registerBlockedReason =
                            'As inscrições não estão abertas no momento.';
                      } else if (tournament.isFull) {
                        registerBlockedReason =
                            'Todas as vagas deste campeonato já foram preenchidas.';
                      }
                    }
                  }

                  return ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 164,
                      minHeight: 36,
                      maxHeight: 36,
                    ),
                    child: AppBlockedAction(
                      blockedReason: registerBlockedReason,
                      child: AppButton(
                        text: buttonText,
                        icon: buttonIcon,
                        size: AppButtonSize.small,
                        variant: buttonVariant,
                        customColor: customButtonColor,
                        onPressed: registerBlockedReason != null
                            ? null
                            : onRegisterAction,
                      ),
                    ),
                  );
                },
              ),
          ],
        );
    },
  );
  }
}
