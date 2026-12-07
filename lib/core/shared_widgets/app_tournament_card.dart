import 'package:flutter/material.dart';
import '../../features/tournaments/models/tournament_summary_dto.dart';
import '../theme/theme.dart';
import 'tournament_card_sections.dart';

/// Card oficial de exibição de Campeonatos na Arena Competitiva (Shared Widget - SRP & Dumb UI).
/// Remodelado em formato estendido horizontal com capa panorâmica à esquerda e informações à direita.
class AppTournamentCard extends StatefulWidget {
  final TournamentSummaryDto tournament;
  final VoidCallback? onTap;

  const AppTournamentCard({
    super.key,
    required this.tournament,
    this.onTap,
  });

  @override
  State<AppTournamentCard> createState() => _AppTournamentCardState();
}

class _AppTournamentCardState extends State<AppTournamentCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tournament;
    final isOpen = t.isRegistrationOpen;

    final Color borderColor = isOpen
        ? AppColors.dotaGold.withValues(alpha: _isHovered ? 0.70 : 0.45)
        : (_isHovered
            ? AppColors.borderHighlight
            : AppColors.border.withValues(alpha: 0.80));

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _isHovered
                ? AppColors.surfaceHighlight.withValues(alpha: 0.35)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: 1.0, // Largura estritamente fixa para eliminar layout shift/tremor
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.36 : 0.20),
                blurRadius: _isHovered ? 14 : 6,
                offset: const Offset(0, 3),
              ),
              if (_isHovered && isOpen)
                BoxShadow(
                  color: AppColors.dotaGold.withValues(alpha: 0.08),
                  blurRadius: 10,
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(12),
              splashColor: AppColors.dotaGold.withValues(alpha: 0.06),
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Alterna para layout vertical antes que os chips técnicos sofram truncamento (< 740px)
                  final bool isMobile = constraints.maxWidth < 740;

                  // Em telas estreitas / mobile: layout vertical com altura intrínseca (zero overflow)
                  if (isMobile) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Banner no topo
                        SizedBox(
                          height: 108,
                          child: TournamentCardBanner(
                            tournament: t,
                            width: double.infinity,
                            isVertical: true,
                          ),
                        ),

                        // 2. Conteúdo mobile abaixo
                        TournamentCardMobileContent(
                          tournament: t,
                          isHovered: _isHovered,
                        ),
                      ],
                    );
                  }

                  // Em telas médias / desktop: padrão unificado com fundo panorâmico e gradiente de proteção
                  return SizedBox(
                    height: 168.0,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: FractionallySizedBox(
                            widthFactor: 0.62,
                            heightFactor: 1.0,
                            child: ShaderMask(
                              shaderCallback: (rect) => const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.transparent,
                                  Colors.white,
                                  Colors.white,
                                ],
                                stops: [0.0, 0.28, 1.0],
                              ).createShader(rect),
                              blendMode: BlendMode.dstIn,
                              child: t.hasBanner
                                  ? Image.network(
                                      t.resolvedBannerUrl!,
                                      fit: BoxFit.cover,
                                      alignment: Alignment.centerRight,
                                      filterQuality: FilterQuality.high,
                                      errorBuilder: (_, __, ___) =>
                                          _buildDefaultBanner(),
                                    )
                                  : _buildDefaultBanner(),
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                AppColors.surface.withValues(alpha: 0.96),
                                AppColors.surface.withValues(alpha: 0.72),
                                AppColors.surface.withValues(alpha: 0.20),
                              ],
                              stops: const [0.0, 0.46, 1.0],
                            ),
                          ),
                        ),
                        TournamentCardContent(
                          tournament: t,
                          isHovered: _isHovered,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultBanner() {
    return Image.asset(
      'assets/images/default_tournament_banner.png',
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.canvasSurface,
      ),
    );
  }
}
