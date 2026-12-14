import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/navigation/app_mode.dart';
import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/theme/theme.dart';
import '../../admin/pending_results/controllers/admin_pending_results_controller.dart';
import '../../auth/models/login_response.dart';
import '../../pro_matches/controllers/pro_matches_controller.dart';
import '../../tsurus_live/controllers/tsurus_live_controller.dart';
import 'user_profile_menu.dart';

/// Item de menu para a barra lateral
class SidebarNavItem {
  final String label;
  final IconData icon;
  final String routePath;
  final List<SidebarNavItem> children;

  const SidebarNavItem({
    required this.label,
    required this.icon,
    required this.routePath,
    this.children = const [],
  });

  bool get hasChildren => children.isNotEmpty;
}

/// Menu Lateral (Sidebar Oficial Tsurus Plus+).
/// Renderiza a navegação da plataforma com suporte a alternância dinâmica
/// entre Modo Jogador e Painel Admin para administradores autorizados.
class DesktopSidebar extends StatefulWidget {
  final String currentRoute;
  final VoidCallback? onNavigate;

  const DesktopSidebar({
    super.key,
    this.currentRoute = '/',
    this.onNavigate,
  });

  /// Itens internos da Arena Tsurus (Modo Jogador)
  static const List<SidebarNavItem> playerNavItems = [
    SidebarNavItem(
      label: 'Início',
      icon: Icons.sports_esports_rounded,
      routePath: '/',
    ),
    SidebarNavItem(
      label: 'Torneios',
      icon: Icons.emoji_events_rounded,
      routePath: '/tournaments',
    ),
    SidebarNavItem(
      label: 'Membros',
      icon: Icons.groups_rounded,
      routePath: '/members',
    ),
    SidebarNavItem(
      label: 'Tsurus Live',
      icon: Icons.sensors_rounded,
      routePath: '/live',
    ),
  ];

  /// Itens externos / fora da organização Tsurus (exclusivo do Modo Jogador)
  static const List<SidebarNavItem> externalPlayerNavItems = [
    SidebarNavItem(
      label: 'Cenário Pro',
      icon: Icons.live_tv_rounded,
      routePath: '/pro-matches',
    ),
  ];

  /// Itens de navegação do Painel Admin (Inicia direto em Convites de Acesso)
  static const List<SidebarNavItem> adminNavItems = [
    SidebarNavItem(
      label: 'Convites de Acesso',
      icon: Icons.mark_email_read_rounded,
      routePath: '/admin/invites',
    ),
    SidebarNavItem(
      label: 'Gestão de Membros',
      icon: Icons.manage_accounts_rounded,
      routePath: '/admin/members',
    ),
    SidebarNavItem(
      label: 'Torneios',
      icon: Icons.emoji_events_rounded,
      routePath: '/admin/tournaments',
      children: [
        SidebarNavItem(
          label: 'Criar Torneio',
          icon: Icons.add_circle_outline_rounded,
          routePath: '/admin/tournaments',
        ),
        SidebarNavItem(
          label: 'Pendências de Resultado',
          icon: Icons.fact_check_rounded,
          routePath: '/admin/tournaments/pending-results',
        ),
      ],
    ),
  ];

  @override
  State<DesktopSidebar> createState() => _DesktopSidebarState();
}

class _DesktopSidebarState extends State<DesktopSidebar> {
  bool _isTournamentsExpanded = true;

  @override
  void didUpdateWidget(covariant DesktopSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentRoute.startsWith('/admin/tournaments') &&
        !_isTournamentsExpanded) {
      _isTournamentsExpanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LoginResponse?>(
      valueListenable: TokenStorage.profileNotifier,
      builder: (context, profile, _) {
        final canManage = profile?.canManageTournaments ?? false;

        return ValueListenableBuilder<AppMode>(
          valueListenable: AppModeState.currentMode,
          builder: (context, activeMode, _) {
            final isAdminView = canManage && activeMode == AppMode.admin;
            final activeItems = isAdminView
                ? DesktopSidebar.adminNavItems
                : DesktopSidebar.playerNavItems;

            return Container(
              width: 270,
              decoration: BoxDecoration(
                color: AppColors.navSurface,
                border: Border(
                  right: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.8),
                    width: 1.0,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),

                  // 1. Seletor de Modo Segmentado (Visível exclusivamente para administradores)
                  if (canManage) ...[
                    _buildModeSwitcher(context, activeMode),
                    const SizedBox(height: 8),
                    const Divider(color: AppColors.border, height: 1),
                  ],

                  // 3. Lista de Itens de Navegação do Modo Ativo
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      children: [
                        if (!isAdminView) _buildSectionLabel('COMUNIDADE TSURUS'),
                        ...activeItems.map((item) {
                          if (item.hasChildren) {
                            return _buildExpandableNavGroup(context, item);
                          }
                          final isSelected = widget.currentRoute == item.routePath ||
                              (item.routePath != '/' &&
                                  widget.currentRoute.startsWith(item.routePath));

                          return _buildNavItem(context, item, isSelected);
                        }),

                        // Seção separada para o cenário competitivo mundial (exclusiva do Modo Jogador)
                        if (!isAdminView) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 10,
                            ),
                            child: Divider(
                              color: AppColors.border.withValues(alpha: 0.75),
                              height: 1,
                            ),
                          ),
                          _buildSectionLabel('MUNDO DOTA 2'),
                          ...DesktopSidebar.externalPlayerNavItems.map((item) {
                            final isSelected = widget.currentRoute == item.routePath ||
                                widget.currentRoute.startsWith(item.routePath);

                            return _buildNavItem(context, item, isSelected);
                          }),
                        ],
                      ],
                    ),
                  ),

                  const Divider(color: AppColors.border, height: 1),

                  // 4. Rodapé com Perfil do Usuário e Logout (Reativo via profileNotifier)
                  _buildFooter(context, profile),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Seletor de Modo Segmentado (Modo Jogador vs Painel Admin)
  Widget _buildModeSwitcher(BuildContext context, AppMode currentMode) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 4, 10, 4),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Aba 1: Modo Jogador
          Expanded(
            child: _buildSwitcherTab(
              context: context,
              label: 'Jogador',
              icon: Icons.sports_esports_rounded,
              isSelected: currentMode == AppMode.player,
              accentColor: AppColors.primaryNeon,
              onTap: () {
                if (currentMode != AppMode.player) {
                  AppModeState.setMode(AppMode.player);
                  context.go(AppModeState.lastPlayerRoute);
                }
              },
            ),
          ),
          const SizedBox(width: 3),
          // Aba 2: Painel Admin
          Expanded(
            child: _buildSwitcherTab(
              context: context,
              label: 'Admin',
              icon: Icons.admin_panel_settings_rounded,
              isSelected: currentMode == AppMode.admin,
              accentColor: AppColors.dotaGold,
              onTap: () {
                if (currentMode != AppMode.admin) {
                  AppModeState.setMode(AppMode.admin);
                  context.go(AppModeState.lastAdminRoute);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitcherTab({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.7)
                : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    spreadRadius: 0.5,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? accentColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: AppColors.textSecondary.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  Widget _buildExpandableNavGroup(BuildContext context, SidebarNavItem group) {
    final bool hasSelectedChild =
        widget.currentRoute.startsWith(group.routePath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _isTournamentsExpanded = !_isTournamentsExpanded;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: hasSelectedChild && !_isTournamentsExpanded
                    ? AppColors.primary.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: hasSelectedChild && !_isTournamentsExpanded
                      ? AppColors.primaryNeon.withValues(alpha: 0.65)
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    group.icon,
                    size: 20,
                    color: hasSelectedChild
                        ? AppColors.primaryNeon
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      group.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            hasSelectedChild ? FontWeight.w700 : FontWeight.w500,
                        color: hasSelectedChild
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!_isTournamentsExpanded)
                    _buildPendingCountBadge(),
                  const SizedBox(width: 4),
                  Icon(
                    _isTournamentsExpanded
                        ? Icons.expand_more_rounded
                        : Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isTournamentsExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: group.children.map((child) {
                final bool isChildSelected =
                    child.routePath == '/admin/tournaments'
                        ? widget.currentRoute == '/admin/tournaments'
                        : widget.currentRoute == child.routePath ||
                            widget.currentRoute
                                .startsWith('${child.routePath}/');

                return _buildNavItem(
                  context,
                  child,
                  isChildSelected,
                  isSubItem: true,
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildPendingCountBadge() {
    return ValueListenableBuilder<int>(
      valueListenable: AdminPendingResultsController.pendingCountNotifier,
      builder: (context, count, _) {
        if (count <= 0) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          margin: const EdgeInsets.only(left: 6),
          decoration: BoxDecoration(
            color: AppColors.dotaGold,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            count > 99 ? '99+' : count.toString(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    SidebarNavItem item,
    bool isSelected, {
    bool isSubItem = false,
  }) {
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: EdgeInsets.symmetric(
        horizontal: isSubItem ? 12 : 14,
        vertical: isSubItem ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected
              ? AppColors.primaryNeon.withValues(alpha: 0.65)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            item.icon,
            size: isSubItem ? 18 : 20,
            color: isSelected ? AppColors.primaryNeon : AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.label,
              style: TextStyle(
                fontSize: isSubItem ? 13 : 13.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (item.routePath == '/admin/tournaments/pending-results')
            _buildPendingCountBadge(),
          if (item.routePath == '/live')
            ValueListenableBuilder<int>(
              valueListenable: TsurusLiveController.liveCountNotifier,
              builder: (context, liveCount, _) {
                if (liveCount <= 0) return const SizedBox.shrink();
                return Tooltip(
                  message:
                      '$liveCount ${liveCount == 1 ? "streamer ao vivo" : "streamers ao vivo"}',
                  child: Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryNeon,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryNeon.withValues(alpha: 0.75),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          if (item.routePath == '/pro-matches')
            ValueListenableBuilder<int>(
              valueListenable: ProMatchesController.liveMatchesCountNotifier,
              builder: (context, liveCount, _) {
                if (liveCount <= 0) return const SizedBox.shrink();
                return Tooltip(
                  message:
                      '$liveCount ${liveCount == 1 ? "partida ao vivo" : "partidas ao vivo"}',
                  child: Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryNeon,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryNeon.withValues(alpha: 0.75),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          widget.onNavigate?.call();
          if (widget.currentRoute != item.routePath) {
            context.go(item.routePath);
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: content,
      ),
    );
  }

  Widget _buildFooter(BuildContext context, LoginResponse? profile) {
    final name = profile?.displayName ?? 'Admin';
    final role = profile?.role ?? 'User';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                widget.onNavigate?.call();
                if (widget.currentRoute != '/profile') {
                  context.go('/profile');
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Row(
                  children: [
                    AppAvatar.steamOrBrand(
                      avatarUrl: profile?.dotaAvatarUrl,
                      size: 32,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            role.toUpperCase(),
                            style: TextStyle(
                              color: profile?.isSuperAdmin == true
                                  ? AppColors.dotaGold
                                  : AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppIconButton(
            icon: Icons.logout_rounded,
            size: AppIconButtonSize.small,
            variant: AppIconButtonVariant.ghost,
            tooltip: 'Sair da Conta',
            onPressed: () => UserProfileMenu.confirmAndLogout(context),
          ),
        ],
      ),
    );
  }
}
