import 'package:flutter/material.dart';

import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/theme/theme.dart';
import '../../tsurus_live/controllers/tsurus_live_controller.dart';
import '../models/home_destination.dart';
import 'widgets/home_destination_card.dart';
import 'widgets/home_hero_banner.dart';

/// Página de Início (Home) do Modo Jogador.
/// Ocupa toda a área útil abaixo da TopBar com a arte oficial do Tsurus ao fundo,
/// cabeçalho alinhado à esquerda e os 3 cards de acesso rápido na base.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppPageLayout.horizontalPadding(context);
    final isDesktopGrid = screenWidth >= 900;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isUltrawide = constraints.maxWidth > 1920;

        return Stack(
          children: [
            // Base sólida do tema para telas Ultrawide (> 1920px)
            const Positioned.fill(
              child: ColoredBox(color: AppColors.background),
            ),

            // Fundo limitado a 1920px para preservar o recorte do Tsurus em Ultrawide
            Positioned.fill(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1920),
                  child: SizedBox.expand(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Arte oficial do Tsurus
                        Image.asset(
                          'assets/images/auth_background.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          filterQuality: FilterQuality.medium,
                        ),

                        // 2. Gradiente horizontal escuro à esquerda para leitura nítida sem caixa
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                AppColors.background.withValues(alpha: 0.92),
                                AppColors.canvasSurface.withValues(alpha: 0.72),
                                AppColors.background.withValues(alpha: 0.35),
                              ],
                              stops: const [0.0, 0.52, 1.0],
                            ),
                          ),
                        ),

                        // 3. Gradiente vertical inferior para dar base sólida aos 3 cards
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.background.withValues(alpha: 0.84),
                                AppColors.background.withValues(alpha: 0.96),
                              ],
                              stops: const [0.35, 0.78, 1.0],
                            ),
                          ),
                        ),

                        // 4. Vinheta lateral suave quando a tela passa de 1920px (Ultrawide)
                        if (isUltrawide)
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  AppColors.background,
                                  Colors.transparent,
                                  Colors.transparent,
                                  AppColors.background,
                                ],
                                stops: [0.0, 0.12, 0.88, 1.0],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 5. Conteúdo com scroll seguro em 2 blocos (Topo à esquerda / Cards na base)
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      isDesktopGrid ? 64 : 28,
                      horizontalPadding,
                      isDesktopGrid ? 40 : 28,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Bloco superior: Título e texto alinhados à esquerda
                        const Align(
                          alignment: Alignment.topLeft,
                          child: HomeHeroBanner(),
                        ),

                        // Bloco inferior: Título + 3 Cards dentro do banner
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: isDesktopGrid ? 40 : 28),
                            Row(
                              children: [
                                const Icon(
                                  Icons.explore_rounded,
                                  size: 18,
                                  color: AppColors.dotaGold,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'EXPLORE A ARENA',
                                  style: AppText.h4.copyWith(
                                    letterSpacing: 1.1,
                                    color: AppColors.onBackground,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ValueListenableBuilder<int>(
                              valueListenable:
                                  TsurusLiveController.liveCountNotifier,
                              builder: (context, tsurusLiveCount, _) {
                                final destinations =
                                    HomeDestination.resolvePlayerDestinations(
                                  tsurusLiveCount: tsurusLiveCount,
                                );

                                if (isDesktopGrid) {
                                  return IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (int i = 0;
                                            i < destinations.length;
                                            i++) ...[
                                          if (i > 0) const SizedBox(width: 18),
                                          Expanded(
                                            child: HomeDestinationCard(
                                              destination: destinations[i],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                }

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (int i = 0;
                                        i < destinations.length;
                                        i++) ...[
                                      if (i > 0) const SizedBox(height: 14),
                                      HomeDestinationCard(
                                        destination: destinations[i],
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
