import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../controllers/tournament_details_controller.dart';

/// Barra de Abas de Navegação Independente do Campeonato (SRP & Responsive).
/// Delega a renderização responsiva para o componente compartilhado [AppNavTabBar].
class TournamentHeaderTabs extends StatelessWidget {
  final TournamentDetailsController controller;
  final bool canManage;
  final ValueChanged<TournamentDetailTab> onSelectTab;

  const TournamentHeaderTabs({
    super.key,
    required this.controller,
    required this.canManage,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = controller.visibleTabsFor(canManage: canManage);
    final draftBlockedReason =
        controller.draftTabBlockedReasonFor(canManage: canManage);

    return AppNavTabBar<TournamentDetailTab>(
      selectedValue: controller.activeTab,
      onSelect: onSelectTab,
      tabs: tabs
          .map(
            (tab) => AppNavTabData<TournamentDetailTab>(
              value: tab,
              label: tab.label,
              icon: tab.icon,
              isLive: tab == TournamentDetailTab.draft && controller.isDraftLive,
              blockedReason:
                  tab == TournamentDetailTab.draft ? draftBlockedReason : null,
            ),
          )
          .toList(),
    );
  }
}
