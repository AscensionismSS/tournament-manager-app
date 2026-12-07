import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../controllers/tsurus_live_controller.dart';

/// Barra superior canônica da tela Tsurus Live.
/// - Linha 1: [AppSearchBar] (46px) para busca por nick ou canal da Twitch.
/// - Linha 2: Sub-abas ([AppNavTabBar]: Live Now e Streamers) à esquerda + botão Atualizar (46px) à direita.
class TsurusLiveHeaderBar extends StatelessWidget {
  final TsurusLiveController controller;
  final VoidCallback onRefresh;

  const TsurusLiveHeaderBar({
    super.key,
    required this.controller,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      AppNavTabData<TsurusLiveTab>(
        value: TsurusLiveTab.liveNow,
        label: 'Live Now',
        icon: Icons.sensors_rounded,
        count: controller.liveCount,
        isLive: controller.liveCount > 0,
      ),
      AppNavTabData<TsurusLiveTab>(
        value: TsurusLiveTab.streamers,
        label: 'Streamers',
        icon: Icons.live_tv_rounded,
        count: controller.totalStreamers,
      ),
    ];

    final navTabBar = AppNavTabBar<TsurusLiveTab>(
      tabs: tabs,
      selectedValue: controller.activeTab,
      onSelect: controller.setTab,
      compactPrefixIcon: Icons.live_tv_rounded,
    );

    final refreshButton = AppButton.primary(
      text: controller.refreshButtonLabel,
      icon: Icons.refresh_rounded,
      size: AppButtonSize.medium,
      isLoading: controller.isRefreshing,
      onPressed: controller.canRefresh ? onRefresh : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          controller: controller.searchController,
          labelText: 'Buscar streamers',
          hintText: 'Digite o nick ou canal da Twitch...',
          debounceDuration: const Duration(milliseconds: 250),
          onSearch: controller.onSearchChanged,
          onClear: controller.clearSearch,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 680;
            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  navTabBar,
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: refreshButton,
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: navTabBar),
                const SizedBox(width: 12),
                refreshButton,
              ],
            );
          },
        ),
      ],
    );
  }
}
