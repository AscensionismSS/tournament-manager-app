import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/home_destination.dart';

/// Cartão clicável de navegação rápida da Página de Início.
/// Reutiliza [AppCard] com realce suave no hover e transição direta via GoRouter.
class HomeDestinationCard extends StatefulWidget {
  final HomeDestination destination;

  const HomeDestinationCard({
    super.key,
    required this.destination,
  });

  @override
  State<HomeDestinationCard> createState() => _HomeDestinationCardState();
}

class _HomeDestinationCardState extends State<HomeDestinationCard> {
  bool _isHovered = false;

  void _navigate() {
    context.go(widget.destination.route);
  }

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;
    final accent = dest.accentColor;
    final hoverTransform = Matrix4.identity()
      ..setTranslationRaw(0.0, _isHovered ? -3.0 : 0.0, 0.0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: hoverTransform,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: AppCard(
          backgroundOpacity: 0.88,
          borderColor: _isHovered ? accent.withValues(alpha: 0.85) : null,
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _navigate,
              borderRadius: BorderRadius.circular(18),
              splashColor: accent.withValues(alpha: 0.12),
              highlightColor: accent.withValues(alpha: 0.06),
              child: Stack(
                children: [
                  if (dest.backgroundAsset != null) ...[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.75, 0.2),
                            radius: 0.85,
                            colors: [
                              accent.withValues(alpha: _isHovered ? 0.18 : 0.12),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: _isHovered ? 0.90 : 0.76,
                        child: Image.asset(
                          dest.backgroundAsset!,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              AppColors.surface.withValues(alpha: 0.98),
                              AppColors.surface.withValues(alpha: 0.92),
                              AppColors.surface.withValues(alpha: 0.62),
                              AppColors.surface.withValues(alpha: 0.14),
                            ],
                            stops: const [0.0, 0.48, 0.72, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Faixa sutil superior na cor de destaque do destino
                          Container(
                            height: 3,
                            color: accent.withValues(alpha: _isHovered ? 1.0 : 0.65),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Ícone temático + Tag / Indicador AO VIVO
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: accent.withValues(alpha: 0.14),
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.45),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Icon(
                                        dest.icon,
                                        size: 22,
                                        color: accent,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (dest.showLiveBadge &&
                                        dest.liveCountNotifier != null)
                                      _LiveBadge(
                                        listenable: dest.liveCountNotifier!,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 18),

                                // Título do módulo
                                Text(
                                  dest.title,
                                  style: AppText.h3.copyWith(fontSize: 20),
                                ),
                                const SizedBox(height: 8),

                                // Descrição curta
                                Text(
                                  dest.description,
                                  style: AppText.bodyMedium.copyWith(
                                    color: dest.backgroundAsset != null
                                        ? AppColors.secondary
                                            .withValues(alpha: 0.88)
                                        : AppColors.textSecondary,
                                    height: 1.5,
                                    shadows: dest.backgroundAsset != null
                                        ? [
                                            Shadow(
                                              color: AppColors.background
                                                  .withValues(alpha: 0.85),
                                              blurRadius: 8,
                                              offset: const Offset(0, 1),
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Chamada de ação no rodapé
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                        child: Row(
                          children: [
                            Text(
                              dest.ctaLabel,
                              style: AppText.label.copyWith(
                                color: accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            AnimatedSlide(
                              duration: const Duration(milliseconds: 160),
                              offset: _isHovered
                                  ? const Offset(0.22, 0)
                                  : Offset.zero,
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  final ValueListenable<int> listenable;

  const _LiveBadge({required this.listenable});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: listenable,
      builder: (context, liveCount, _) {
        if (liveCount <= 0) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryNeon.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primaryNeon.withValues(alpha: 0.7),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryNeon,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'AO VIVO • $liveCount',
                style: AppText.badgeText(
                  color: AppColors.onBackground,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
