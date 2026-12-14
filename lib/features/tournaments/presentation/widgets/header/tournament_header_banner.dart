import 'package:flutter/material.dart';
import '../../../../../core/theme/theme.dart';
import '../../../models/tournament_dto.dart';

/// Banner visual da página de detalhes do campeonato (Dumb UI).
/// Renderiza:
/// - Imagem de capa (com suporte a resolvedBannerUrl) ou banner padrão oficial.
/// - Faixa de alerta de suspensão de envio de resultados (Result Submission Lock).
class TournamentHeaderBanner extends StatelessWidget {
  final TournamentDto tournament;

  const TournamentHeaderBanner({
    super.key,
    required this.tournament,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bloco do Banner limpo (sem chips/texto por cima para preservar 100% da arte)
        LayoutBuilder(
          builder: (context, constraints) {
            final double responsiveHeight =
                (constraints.maxWidth / 3.2).clamp(160.0, 280.0);

            return SizedBox(
              height: responsiveHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Imagem em qualidade total ou Fallback
                  if (tournament.hasBanner)
                    Image.network(
                      tournament.resolvedBannerUrl!,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => _buildFallbackBanner(),
                    )
                  else
                    _buildFallbackBanner(),

                  // Vinheta sutil apenas nas bordas para integrar com o card
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.25),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        // Faixa Informativa Exclusiva quando o Torneio estiver com envio de resultados travado (e ainda não finalizado)
        if (tournament.isResultSubmissionLocked &&
            !tournament.status.isFinished)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.feedbackError.withValues(alpha: 0.10),
              border: Border(
                top: BorderSide(
                  color: AppColors.feedbackError.withValues(alpha: 0.35),
                  width: 1.0,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_clock_rounded,
                  size: 16,
                  color: AppColors.feedbackError,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ENVIO DE RESULTADOS SUSPENSO PELA ORGANIZAÇÃO: ${tournament.resultLockReasonLabel}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.feedbackError,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      color: AppColors.surfaceHighlight,
      child: Image.asset(
        'assets/images/default_tournament_banner.png',
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
