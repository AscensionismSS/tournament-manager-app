import 'package:flutter/material.dart';
import '../../../../core/models/system_security_settings.dart';
import '../../../../core/services/system_security_service.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/draft_team_dto.dart';

/// Botão de mira discreto para rolar a tela até o card do time em foco.
class _DraftFocusTeamButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;

  const _DraftFocusTeamButton({
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: Icons.my_location_rounded,
      tooltip: tooltip,
      variant: AppIconButtonVariant.ghost,
      size: AppIconButtonSize.compact,
      onPressed: onPressed,
    );
  }
}

/// Banner contextual de HUD para a Fase 1 (Seleção de Capitães).
class DraftCaptainsHudBanner extends StatelessWidget {
  final DraftTeamDto? targetTeam;
  final bool isReplacing;
  final bool allCaptainsAssigned;
  final bool canManage;
  final VoidCallback? onFocusTeam;
  final int? assignedCaptainsCount;
  final int? totalCaptainsRequired;

  const DraftCaptainsHudBanner({
    super.key,
    required this.targetTeam,
    this.isReplacing = false,
    this.allCaptainsAssigned = false,
    this.canManage = true,
    this.onFocusTeam,
    this.assignedCaptainsCount,
    this.totalCaptainsRequired,
  });

  @override
  Widget build(BuildContext context) {
    final team = targetTeam;
    final Widget? captainsBadge =
        assignedCaptainsCount != null && totalCaptainsRequired != null
            ? AppBadge(
                label: '$assignedCaptainsCount / $totalCaptainsRequired CAPITÃES',
                variant: allCaptainsAssigned
                    ? AppBadgeVariant.success
                    : AppBadgeVariant.neutral,
                customColor: allCaptainsAssigned ? AppColors.dotaGold : null,
              )
            : null;

    if (isReplacing && team != null) {
      return AppStatusBanner(
        icon: Icons.swap_horiz_rounded,
        accentColor: AppColors.primaryNeon,
        prefixLabel: 'SUBSTITUIÇÃO DE CAPITÃO: ',
        message: canManage
            ? 'Selecione o novo capitão para ${team.name.toUpperCase()} no Bucket [+] à direita.'
            : 'Aguardando o administrador substituir o capitão de ${team.name.toUpperCase()}...',
        badge: captainsBadge,
        trailing: onFocusTeam != null
            ? _DraftFocusTeamButton(
                onPressed: onFocusTeam!,
                tooltip: 'Ir para ${team.name}',
              )
            : null,
      );
    }

    if (allCaptainsAssigned || team == null) {
      return AppStatusBanner(
        icon: Icons.check_circle_outline_rounded,
        accentColor: AppColors.dotaGoldLight,
        prefixLabel: 'CAPITÃES DEFINIDOS: ',
        message: canManage
            ? 'Todos os capitães foram escolhidos. Você já pode avançar para a próxima fase ou ajustar um capitão.'
            : 'Todos os capitães foram escolhidos — Aguardando o administrador avançar para a próxima fase.',
        badge: captainsBadge,
      );
    }

    return AppStatusBanner(
      icon: Icons.shield_outlined,
      accentColor: AppColors.dotaGoldLight,
      prefixLabel: 'SELEÇÃO DE CAPITÃO: ',
      highlightText: team.name.toUpperCase(),
      highlightColor: AppColors.dotaGold,
      message: canManage
          ? ' — Selecione o capitão no Bucket [+] à direita, ou clique em outra equipe.'
          : ' — Aguardando o administrador escolher o capitão.',
      badge: captainsBadge,
      trailing: onFocusTeam != null
          ? _DraftFocusTeamButton(
              onPressed: onFocusTeam!,
              tooltip: 'Ir para ${team.name}',
            )
          : null,
    );
  }
}

/// Banner contextual de HUD para a Fase de Reservas / Draft Consolidado.
class DraftReservesHudBanner extends StatelessWidget {
  final DraftTeamDto reserveTeam;
  final bool isSubstituting;
  final bool isDraftCompleted;
  final bool canManage;
  final VoidCallback? onFocusTeam;

  const DraftReservesHudBanner({
    super.key,
    required this.reserveTeam,
    required this.isSubstituting,
    required this.isDraftCompleted,
    this.canManage = true,
    this.onFocusTeam,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = onFocusTeam != null
        ? _DraftFocusTeamButton(
            onPressed: onFocusTeam!,
            tooltip: isSubstituting
                ? 'Ir para o card em substituição'
                : 'Ir para ${reserveTeam.name}',
          )
        : null;

    if (isSubstituting) {
      return AppStatusBanner(
        icon: Icons.swap_horiz_rounded,
        accentColor: AppColors.primaryNeon,
        prefixLabel: 'SUBSTITUIÇÃO EM ANDAMENTO: ',
        message: canManage
            ? 'Selecione o substituto no Bucket [+] à direita, ou clique em CANCELAR na equipe.'
            : 'Aguardando o administrador selecionar o substituto...',
        trailing: trailing,
      );
    }

    if (isDraftCompleted) {
      if (!canManage) {
        return const AppStatusBanner(
          icon: Icons.check_circle_outline_rounded,
          accentColor: AppColors.dotaGoldLight,
          prefixLabel: 'DRAFT CONSOLIDADO: ',
          message:
              'Todos os times foram definidos — Aguardando o administrador iniciar as partidas do campeonato.',
        );
      }

      return AppStatusBanner(
        icon: Icons.check_circle_outline_rounded,
        accentColor: AppColors.dotaGoldLight,
        prefixLabel: 'DRAFT CONSOLIDADO: ',
        highlightText: reserveTeam.name.toUpperCase(),
        highlightColor: AppColors.dotaGold,
        message:
            ' (${reserveTeam.reserves.length}/2 Reservas) — Draft finalizado. Substituições e ajustes de reservas continuam liberados.',
        trailing: trailing,
      );
    }

    if (!canManage) {
      return const AppStatusBanner(
        icon: Icons.shield_outlined,
        accentColor: AppColors.dotaGoldLight,
        prefixLabel: 'FASE DE RESERVAS: ',
        message:
            'Aguardando o administrador alocar os reservas e finalizar o Draft.',
      );
    }

    return AppStatusBanner(
      icon: Icons.shield_outlined,
      accentColor: AppColors.dotaGoldLight,
      prefixLabel: 'FASE DE RESERVAS: ',
      highlightText: reserveTeam.name.toUpperCase(),
      highlightColor: AppColors.dotaGold,
      message:
          ' (${reserveTeam.reserves.length}/2 Reservas) — Selecione no Bucket [+] para adicionar reserva, clique em outra equipe ou finalize o Draft.',
      trailing: trailing,
    );
  }
}

/// Banner contextual de HUD para o Turno Atual do Snake Draft (Fase de Titulares).
class DraftSnakeTurnHudBanner extends StatelessWidget {
  final DraftTeamDto? turnTeam;
  final bool isPausedForSubstitution;
  final bool isStartersComplete;
  final bool canManage;
  final VoidCallback? onFocusTeam;

  const DraftSnakeTurnHudBanner({
    super.key,
    required this.turnTeam,
    this.isPausedForSubstitution = false,
    this.isStartersComplete = false,
    this.canManage = true,
    this.onFocusTeam,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SystemSecuritySettings>(
      valueListenable: SystemSecurityService.instance.settingsNotifier,
      builder: (context, security, _) {
        if (security.isDraftPicksLocked) {
          return const AppStatusBanner(
            icon: Icons.lock_outline_rounded,
            accentColor: AppColors.primaryNeon,
            prefixLabel: 'ESCOLHAS DE DRAFT TRAVADAS: ',
            message:
                'A seleção de jogadores está temporariamente suspensa pela administração.',
          );
        }

        if (isPausedForSubstitution) {
          return AppStatusBanner(
            icon: Icons.swap_horiz_rounded,
            accentColor: AppColors.primaryNeon,
            prefixLabel: 'SUBSTITUIÇÃO EM ANDAMENTO: ',
            message: canManage
                ? 'Selecione o substituto no Bucket [+] à direita, ou clique em CANCELAR na equipe.'
                : 'Aguardando o administrador selecionar o substituto...',
            trailing: onFocusTeam != null
                ? _DraftFocusTeamButton(
                    onPressed: onFocusTeam!,
                    tooltip: 'Ir para o card em substituição',
                  )
                : null,
          );
        }

        final activeTurnTeam = turnTeam;
        if (isStartersComplete || activeTurnTeam == null) {
          return AppStatusBanner(
            icon: Icons.check_circle_outline_rounded,
            accentColor: AppColors.dotaGoldLight,
            prefixLabel: 'TITULARES COMPLETOS: ',
            message: canManage
                ? 'Todos os titulares foram escolhidos. Você já pode avançar para a próxima fase ou realizar substituições.'
                : 'Todos os titulares foram escolhidos — Aguardando o administrador avançar para a próxima fase.',
          );
        }

        return AppStatusBanner(
          icon: Icons.sports_esports_rounded,
          accentColor: AppColors.dotaGold,
          prefixLabel: 'TURNO ATUAL DE ESCOLHA: ',
          highlightText: activeTurnTeam.name.toUpperCase(),
          highlightColor: Colors.white,
          message: canManage
              ? ' — Selecione o titular no Bucket [+] à direita.'
              : ' — Aguardando o administrador escolher o titular.',
          trailing: onFocusTeam != null
              ? _DraftFocusTeamButton(
                  onPressed: onFocusTeam!,
                  tooltip: 'Ir para ${activeTurnTeam.name}',
                )
              : null,
        );
      },
    );
  }
}

/// Aba vertical ancorada no canto direito da tela para reabrir o Bucket de Jogadores.
class DraftCornerBucketOpener extends StatelessWidget {
  final int poolCount;
  final VoidCallback onTap;

  const DraftCornerBucketOpener({
    super.key,
    required this.poolCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: AppColors.dotaGold.withValues(alpha: 0.15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.dotaGold.withValues(alpha: 0.6),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dotaGold.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: AppColors.dotaGold,
                ),
                const SizedBox(height: 8),
                const Icon(
                  Icons.storage_rounded,
                  size: 16,
                  color: AppColors.dotaGold,
                ),
                const SizedBox(height: 8),
                RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    'BUCKET ($poolCount)',
                    style: AppText.badgeText(
                      fontSize: 10.5,
                      color: AppColors.dotaGold,
                    ).copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
