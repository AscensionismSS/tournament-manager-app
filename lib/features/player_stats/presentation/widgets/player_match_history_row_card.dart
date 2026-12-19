import 'package:flutter/material.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/theme.dart';
import '../../models/player_matches_dto.dart';

/// Card compacto de partida no histórico do jogador com faixa V/D, banner e métricas.
class PlayerMatchHistoryRowCard extends StatelessWidget {
  final PlayerMatchHistoryItemDto item;
  final VoidCallback onTap;

  const PlayerMatchHistoryRowCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resultColor =
        item.isWin ? AppColors.feedbackSuccess : AppColors.feedbackError;
    final bannerUrl = ApiEndpoints.resolveMediaUrl(item.tournamentBannerUrl);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.canvasSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: resultColor.withValues(alpha: 0.50),
            width: 1.1,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: bannerUrl != null
                    ? Image.network(
                        bannerUrl,
                        fit: BoxFit.cover,
                        opacity: const AlwaysStoppedAnimation(0.14),
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/company_logo.jpg',
                          fit: BoxFit.cover,
                          opacity: const AlwaysStoppedAnimation(0.08),
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      )
                    : Image.asset(
                        'assets/images/company_logo.jpg',
                        fit: BoxFit.cover,
                        opacity: const AlwaysStoppedAnimation(0.08),
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
              ),
            ),
            SizedBox(
              height: 63,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: resultColor.withValues(alpha: 0.18),
                      border: Border(
                        right: BorderSide(
                          color: resultColor.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    child: Text(
                      item.resultLetter,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: resultColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Row(
                              children: [
                                Tooltip(
                                  message: item.heroDisplayName,
                                  child: !item.isManualOnly &&
                                          item.heroAsset != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: Image.asset(
                                            item.heroAsset!,
                                            width: 56,
                                            height: 32,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const _TsurusMatchThumb(),
                                          ),
                                        )
                                      : const _TsurusMatchThumb(),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.isManualOnly
                                        ? (item.isWalkover
                                            ? 'W.O.'
                                            : 'Resultado Manual')
                                        : item.heroDisplayName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: item.isManualOnly
                                          ? AppColors.dotaGold
                                          : AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              item.isManualOnly ? '-' : item.formattedKda,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: item.isManualOnly
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              item.isManualOnly
                                  ? '--:--'
                                  : item.formattedDuration,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TsurusMatchThumb extends StatelessWidget {
  const _TsurusMatchThumb();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 56,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Image.asset(
          'assets/images/company_logo.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.sports_esports_rounded,
            size: 18,
            color: AppColors.primaryNeon,
          ),
        ),
      ),
    );
  }
}
