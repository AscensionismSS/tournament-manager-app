import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../models/tsurus_live_dto.dart';
import 'tsurus_live_card_parts.dart';

/// Card largo da aba **Live Now** alinhado ao DNA visual do `AppPlayerCard` (3 zonas):
/// - Faixinha Superior (`30px`): `AO VIVO` + jogo/categoria à esquerda; métricas fixas (`Online há Xm` e `N assistindo`) à direita.
/// - Corpo Principal: identidade (avatar `54px` com dot neon + nickname + `twitch.tv/<login>`) e título da transmissão em destaque.
/// - Rodapé (`36px`): atalho `Perfil Tsurus` à direita.
class TsurusLiveNowCard extends StatelessWidget {
  final TsurusStreamerDto streamer;
  final VoidCallback onOpenTwitch;
  final VoidCallback onOpenProfile;

  const TsurusLiveNowCard({
    super.key,
    required this.streamer,
    required this.onOpenTwitch,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 680;

    return TsurusLiveCardShell(
      isLive: true,
      onTap: onOpenTwitch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _LiveNowTopStrip(streamer: streamer, isCompact: isCompact),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: isCompact
                ? _buildCompactBody(streamer)
                : _buildDesktopBody(streamer),
          ),
          TsurusLiveCardFooter(
            streamer: streamer,
            onOpenProfile: onOpenProfile,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopBody(TsurusStreamerDto streamer) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 210, maxWidth: 260),
          child: _LiveIdentityBlock(streamer: streamer),
        ),
        Container(
          width: 1,
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 18),
          color: AppColors.border.withValues(alpha: 0.65),
        ),
        Expanded(child: _LiveTitleBlock(streamer: streamer)),
      ],
    );
  }

  Widget _buildCompactBody(TsurusStreamerDto streamer) {
    final onlineDuration = streamer.formattedOnlineDuration;
    final viewerCount = streamer.formattedViewerCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LiveIdentityBlock(streamer: streamer),
        const SizedBox(height: 12),
        _LiveTitleBlock(streamer: streamer),
        if (onlineDuration != null || viewerCount != null) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              if (onlineDuration != null)
                TsurusLiveMetricBadge(
                  icon: Icons.schedule_rounded,
                  label: onlineDuration,
                  color: AppColors.textSecondary,
                ),
              if (viewerCount != null)
                TsurusLiveMetricBadge(
                  icon: Icons.visibility_rounded,
                  label: viewerCount,
                  color: AppColors.dotaGoldLight,
                  fontWeight: FontWeight.w700,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LiveNowTopStrip extends StatelessWidget {
  final TsurusStreamerDto streamer;
  final bool isCompact;

  const _LiveNowTopStrip({
    required this.streamer,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final onlineDuration = streamer.formattedOnlineDuration;
    final viewerCount = streamer.formattedViewerCount;

    return Container(
      height: 30,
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
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryNeon,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            streamer.statusLabel,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: AppColors.primaryNeon,
            ),
          ),
          if (streamer.hasGameName) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '•',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary.withValues(alpha: 0.45),
                ),
              ),
            ),
            const Icon(
              Icons.sports_esports_rounded,
              size: 13,
              color: AppColors.dotaGoldLight,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                streamer.gameName!.trim(),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dotaGoldLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const Spacer(),
          if (!isCompact) ...[
            if (onlineDuration != null)
              TsurusLiveMetricBadge(
                icon: Icons.schedule_rounded,
                label: onlineDuration,
                color: AppColors.textSecondary.withValues(alpha: 0.85),
              ),
            if (onlineDuration != null && viewerCount != null)
              const SizedBox(width: 14),
            if (viewerCount != null)
              TsurusLiveMetricBadge(
                icon: Icons.visibility_rounded,
                label: viewerCount,
                color: AppColors.dotaGoldLight,
                fontWeight: FontWeight.w700,
              ),
          ],
        ],
      ),
    );
  }
}

class _LiveIdentityBlock extends StatelessWidget {
  final TsurusStreamerDto streamer;

  const _LiveIdentityBlock({required this.streamer});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TsurusLiveAvatar(avatarUrl: streamer.avatarUrl, isLive: true),
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: streamer.effectiveNickname,
                waitDuration: const Duration(milliseconds: 500),
                child: Text(
                  streamer.effectiveNickname,
                  style: AppText.h3.copyWith(
                    fontSize: 20,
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.live_tv_rounded,
                    size: 13.5,
                    color: AppColors.streamTwitch,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      streamer.twitchDisplayHandle,
                      style: AppText.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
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
    );
  }
}

class _LiveTitleBlock extends StatelessWidget {
  final TsurusStreamerDto streamer;

  const _LiveTitleBlock({required this.streamer});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'TRANSMITINDO AGORA',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
            color: AppColors.textSecondary.withValues(alpha: 0.70),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          streamer.effectiveStreamTitle,
          style: AppText.bodyMedium.copyWith(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            height: 1.25,
            color: Colors.white,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
