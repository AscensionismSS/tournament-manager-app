import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../controllers/admin_pending_results_controller.dart';

/// Barra canônica de busca e filtros para Pendências de Resultado (Modelo MembersFilterBar).
class PendingResultsFilterBar extends StatelessWidget {
  final AdminPendingResultsController controller;

  const PendingResultsFilterBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasActiveFilters = controller.hasActiveFilters;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 680;

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: AppSearchBar(
                      controller: controller.searchController,
                      labelText: 'Buscar pendências',
                      hintText:
                          'Digite o torneio, time, vencedor ou Match ID...',
                      onSearch: (_) {},
                      isLoading: controller.isLoading,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppFilterClearButton(
                    hasActiveFilters: hasActiveFilters,
                    onClear: controller.clearFilters,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppSelectBox<String>(
                value: controller.selectedStatus,
                placeholder: 'Status',
                options: AdminPendingResultsController.statusFilterOptions,
                onChanged: controller.setStatusFilter,
                accentColor: AppColors.dotaGold,
                showSelectedIcon: true,
                width: double.infinity,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'ATUALIZAR',
                  icon: Icons.refresh_rounded,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  isLoading: controller.isLoading,
                  onPressed: controller.fetchSubmissions,
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSearchBar(
              controller: controller.searchController,
              labelText: 'Buscar pendências',
              hintText: 'Digite o torneio, time, vencedor ou Match ID...',
              onSearch: (_) {},
              isLoading: controller.isLoading,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSelectBox<String>(
                  value: controller.selectedStatus,
                  placeholder: 'Status',
                  options: AdminPendingResultsController.statusFilterOptions,
                  onChanged: controller.setStatusFilter,
                  accentColor: AppColors.dotaGold,
                  showSelectedIcon: true,
                  width: 215,
                ),
                const SizedBox(width: 10),
                AppFilterClearButton(
                  hasActiveFilters: hasActiveFilters,
                  onClear: controller.clearFilters,
                ),
                const Spacer(),
                AppButton(
                  text: 'ATUALIZAR',
                  icon: Icons.refresh_rounded,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  isLoading: controller.isLoading,
                  onPressed: controller.fetchSubmissions,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
