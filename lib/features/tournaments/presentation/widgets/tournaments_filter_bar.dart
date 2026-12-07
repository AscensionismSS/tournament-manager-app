import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../controllers/tournaments_controller.dart';
import '../../models/tournament_status.dart';

/// Barra de busca, abas principais ([AppNavTabBar]) e sub-filtro de fase da tela de Torneios.
/// - Linha 1: [AppSearchBar] em largura total (`46px`).
/// - Linha 2: [AppNavTabBar] com contador por aba.
/// - Linha 3 (exclusiva da aba Em Andamento): [AppSelectBox] de fase + [AppFilterClearButton].
class TournamentsFilterBar extends StatelessWidget {
  final TournamentsController controller;

  const TournamentsFilterBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bool isInProgressTab =
        controller.selectedTab == TournamentListTab.inProgress;
    final bool isPhaseActive = controller.selectedInProgressPhase != null;
    final bool hasActiveFilters = controller.hasActiveFilters;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 620;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSearchBar(
              controller: controller.searchController,
              labelText: 'Buscar torneios',
              hintText: 'Digite o nome do campeonato, formato ou campeão...',
              onSearch: controller.onSearchSubmitted,
              isLoading: controller.isLoading,
            ),
            const SizedBox(height: 10),
            AppNavTabBar<TournamentListTab>(
              selectedValue: controller.selectedTab,
              onSelect: controller.setTab,
              compactBreakpoint: 620,
              tabs: TournamentListTab.values
                  .map(
                    (tab) => AppNavTabData<TournamentListTab>(
                      value: tab,
                      label: tab.label,
                      icon: tab.icon,
                      count: controller.countForTab(tab),
                    ),
                  )
                  .toList(),
            ),
            if (isInProgressTab) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (isMobile)
                    Expanded(
                      child: AppSelectBox<TournamentStatus?>(
                        value: controller.selectedInProgressPhase,
                        placeholder: 'Todas as Fases',
                        options: TournamentStatus.inProgressPhaseOptions,
                        onChanged: controller.setInProgressPhaseFilter,
                        height: 46,
                        width: double.infinity,
                        accentColor: AppColors.primaryNeon,
                        showSelectedIcon: true,
                        isFiltered: isPhaseActive,
                        isHighlighted: isPhaseActive,
                      ),
                    )
                  else
                    SizedBox(
                      width: 220,
                      child: AppSelectBox<TournamentStatus?>(
                        value: controller.selectedInProgressPhase,
                        placeholder: 'Todas as Fases',
                        options: TournamentStatus.inProgressPhaseOptions,
                        onChanged: controller.setInProgressPhaseFilter,
                        height: 46,
                        accentColor: AppColors.primaryNeon,
                        showSelectedIcon: true,
                        isFiltered: isPhaseActive,
                        isHighlighted: isPhaseActive,
                      ),
                    ),
                  const SizedBox(width: 10),
                  AppFilterClearButton(
                    hasActiveFilters: hasActiveFilters,
                    onClear: controller.clearFilters,
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
