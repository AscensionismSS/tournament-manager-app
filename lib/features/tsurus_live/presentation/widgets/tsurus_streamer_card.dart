import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../models/tsurus_live_dto.dart';
import 'tsurus_live_card_parts.dart';

/// Card da aba **Streamers** com o DNA visual do `AppPlayerCard` (3 zonas):
/// - Faixinha Superior: status (`AO VIVO` / `OFFLINE`) à esquerda + viewers ou última live à direita.
/// - Corpo Principal: avatar circular (com dot neon se ao vivo), nickname protagonista e `twitch.tv/<login>`.
/// - Rodapé: duração online (se ao vivo) à esquerda + ações compactas (`Perfil Tsurus` e `Twitch`) à direita.
class TsurusStreamerCard extends StatelessWidget {
  final TsurusStreamerDto streamer;
  final VoidCallback onOpenTwitch;
  final VoidCallback onOpenProfile;

  const TsurusStreamerCard({
    super.key,
    required this.streamer,
    required this.onOpenTwitch,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    return TsurusLiveCardShell(
      isLive: streamer.isLive,
      minHeight: 140,
      expandChild: true,
      onTap: onOpenTwitch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StreamerTopStrip(streamer: streamer),
          Expanded(child: _StreamerIdentityBody(streamer: streamer)),
          TsurusLiveCardFooter(
            streamer: streamer,
            onOpenProfile: onOpenProfile,
          ),
        ],
      ),
    );
  }
}

class _StreamerTopStrip extends StatelessWidget {
  final TsurusStreamerDto streamer;

  const _StreamerTopStrip({required this.streamer});

  @override
  Widget build(BuildContext context) {
    final bool isLive = streamer.isLive;
    final String? rightTimeLabel =
        isLive ? streamer.formattedOnlineDuration : streamer.formattedLastLive;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.52),
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.40),
            width: 0.85,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isLive
                  ? AppColors.primaryNeon
                  : AppColors.textSecondary.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            streamer.statusLabel,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: isLive
                  ? AppColors.primaryNeon
                  : AppColors.textSecondary.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(width: 8),
          if (rightTimeLabel != null)
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 12.5,
                    color: isLive
                        ? AppColors.textSecondary.withValues(alpha: 0.85)
                        : AppColors.textSecondary.withValues(alpha: 0.70),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      rightTimeLabel,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w600,
                        color: isLive
                            ? AppColors.textSecondary.withValues(alpha: 0.85)
                            : AppColors.textSecondary.withValues(alpha: 0.75),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StreamerIdentityBody extends StatelessWidget {
  final TsurusStreamerDto streamer;

  const _StreamerIdentityBody({required this.streamer});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TsurusLiveAvatar(
            avatarUrl: streamer.avatarUrl,
            isLive: streamer.isLive,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Tooltip(
                  message: streamer.effectiveNickname,
                  waitDuration: const Duration(milliseconds: 500),
                  child: Text(
                    streamer.effectiveNickname,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 21.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                      height: 1.15,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.live_tv_rounded,
                      size: 13.5,
                      color: AppColors.streamTwitch,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        streamer.twitchDisplayHandle,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
