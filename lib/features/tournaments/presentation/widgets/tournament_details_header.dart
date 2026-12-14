import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/tournament_dto.dart';
import '../../controllers/tournament_details_controller.dart';
import 'header/tournament_header_banner.dart';
import 'header/tournament_header_quick_actions.dart';
import 'header/tournament_header_tabs.dart';

/// Cabeçalho Hero e Barra de Abas da página do Campeonato (SRP & Dumb UI):
/// - Compõe Banner, Metadados, Ações Rápidas e Barra de Navegação Independente.
class TournamentDetailsHeader extends StatelessWidget {
  final TournamentDto tournament;
  final TournamentDetailsController controller;
  final bool canManage;
  final VoidCallback onBack;
  final ValueChanged<TournamentDetailTab> onSelectTab;
  final VoidCallback onRegisterAction;
  final VoidCallback? onOpenRegistrations;
  final VoidCallback onCloseRegistrations;
  final VoidCallback onStartTournament;
  final VoidCallback? onAdvanceToPlayoffs;
  final VoidCallback? onCompleteTournament;
  final VoidCallback? onRevertToGroupStage;
  final VoidCallback? onDeleteTournament;
  final VoidCallback? onLockResults;
  final VoidCallback? onUnlockResults;

  const TournamentDetailsHeader({
    super.key,
    required this.tournament,
    required this.controller,
    required this.canManage,
    required this.onBack,
    required this.onSelectTab,
    required this.onRegisterAction,
    this.onOpenRegistrations,
    required this.onCloseRegistrations,
    required this.onStartTournament,
    this.onAdvanceToPlayoffs,
    this.onCompleteTournament,
    this.onRevertToGroupStage,
    this.onDeleteTournament,
    this.onLockResults,
    this.onUnlockResults,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Linha Superior: Retorno à esquerda e data de criação separada à direita
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AppBackButton(
              label: 'VOLTAR PARA CAMPEONATOS',
              onPressed: onBack,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 13,
                  color: AppColors.textSecondary.withValues(alpha: 0.75),
                ),
                const SizedBox(width: 5),
                Text(
                  'Criado em ${tournament.formattedDateOnly}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 2. Card Principal com Banner e Metadados (Cantos canônicos 12px)
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.80),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Banner Hero (com ações administrativas ancoradas no topo direito)
              Stack(
                children: [
                  TournamentHeaderBanner(
                    tournament: tournament,
                  ),
                  if (canManage)
                    Positioned(
                      top: 12,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.borderHighlight.withValues(
                              alpha: 0.70,
                            ),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.50),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TournamentHeaderQuickActions(
                          tournament: tournament,
                          draftSnapshot: controller.draftSnapshot,
                          canManage: canManage,
                          canAccessDraftRoom: controller.canAccessDraftRoom(
                            canManage: canManage,
                          ),
                          canAdvanceToPlayoffs: controller.canAdvanceToPlayoffs,
                          hasStartedMatches: controller.matches
                              .any((m) => m.isOngoing || m.isCompleted),
                          showAdminActions: true,
                          showPlayerActions: false,
                          onRegisterAction: onRegisterAction,
                          onOpenRegistrations: onOpenRegistrations,
                          onCloseRegistrations: onCloseRegistrations,
                          onStartTournament: onStartTournament,
                          onAdvanceToPlayoffs: onAdvanceToPlayoffs,
                          onCompleteTournament: onCompleteTournament,
                          onRevertToGroupStage: onRevertToGroupStage,
                          onDeleteTournament: onDeleteTournament,
                          onLockResults: onLockResults,
                          onUnlockResults: onUnlockResults,
                        ),
                      ),
                    ),
                ],
              ),

              // Faixa Inferior: Título, Badges, Metadados e Ações Rápidas
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.canvasSurface.withValues(alpha: 0.50),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.55),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Título + Badges fora do banner para não cobrir a arte
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(
                          tournament.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AppBadge.dot(
                              label: tournament.status.label,
                              customColor: tournament.status.color,
                              height: 26,
                            ),
                            AppBadge.pill(
                              label: tournament.formatLabel,
                              icon: Icons.alt_route_rounded,
                              customColor: AppColors.dotaGoldLight,
                              height: 26,
                            ),
                            if (tournament.isResultSubmissionLocked)
                              Tooltip(
                                message: tournament.resultLockReasonLabel,
                                child: const AppBadge(
                                  label: 'RESULTADOS TRAVADOS',
                                  variant: AppBadgeVariant.error,
                                  icon: Icons.lock_clock_rounded,
                                  height: 26,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: AppColors.border.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, headerConstraints) {
                        final metadataWrap = Wrap(
                          spacing: 20,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildMetaItem(
                              icon: Icons.calendar_today_rounded,
                              iconColor: AppColors.dotaGold,
                              label: 'DATA DE INÍCIO',
                              value: tournament.formattedStartDate,
                            ),
                            _buildMetaItem(
                              icon: Icons.event_available_rounded,
                              iconColor: tournament.formattedEndDate != null
                                  ? AppColors.dotaGoldLight
                                  : AppColors.textSecondary,
                              label: 'TÉRMINO',
                              value: tournament.formattedEndDate ??
                                  'Ainda não definido',
                            ),
                            _buildMetaItem(
                              icon: Icons.groups_rounded,
                              iconColor: AppColors.dotaGoldLight,
                              label: 'VAGAS',
                              value: tournament.teamsProgressLabel,
                            ),
                            _buildMetaItem(
                              icon: tournament.entryModeIcon,
                              iconColor: tournament.entryModeColor,
                              label: 'MODALIDADE',
                              value: tournament.entryModeLabel,
                            ),
                          ],
                        );

                        final playerActions = TournamentHeaderQuickActions(
                          tournament: tournament,
                          draftSnapshot: controller.draftSnapshot,
                          canManage: canManage,
                          canAccessDraftRoom: controller.canAccessDraftRoom(
                            canManage: canManage,
                          ),
                          canAdvanceToPlayoffs: controller.canAdvanceToPlayoffs,
                          showAdminActions: false,
                          showPlayerActions: true,
                          onRegisterAction: onRegisterAction,
                          onOpenRegistrations: onOpenRegistrations,
                          onCloseRegistrations: onCloseRegistrations,
                          onStartTournament: onStartTournament,
                          onAdvanceToPlayoffs: onAdvanceToPlayoffs,
                          onCompleteTournament: onCompleteTournament,
                          onRevertToGroupStage: onRevertToGroupStage,
                          onDeleteTournament: onDeleteTournament,
                          onLockResults: onLockResults,
                          onUnlockResults: onUnlockResults,
                        );

                        if (headerConstraints.maxWidth >= 720) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(child: metadataWrap),
                              const SizedBox(width: 16),
                              playerActions,
                            ],
                          );
                        }

                        return Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            metadataWrap,
                            playerActions,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 3. Barra de Navegação Independente de Ponta a Ponta (100% de largura)
        TournamentHeaderTabs(
          controller: controller,
          canManage: canManage,
          onSelectTab: onSelectTab,
        ),
      ],
    );
  }

  Widget _buildMetaItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
