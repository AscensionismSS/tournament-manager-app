import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/feedback/app_feedback.dart';
import '../../../../core/shared_widgets/app_avatar.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/safe_url_launcher.dart';
import '../../models/tsurus_live_dto.dart';

/// Shell visual compartilhado pelos cards da feature **Tsurus Live**,
/// alinhado ao DNA do `AppPlayerCard` (hover, borda neon/dourada, sombra e marca d'água Tsurus).
class TsurusLiveCardShell extends StatefulWidget {
  final bool isLive;
  final VoidCallback onTap;
  final double? minHeight;
  final bool expandChild;
  final Widget child;

  const TsurusLiveCardShell({
    super.key,
    required this.isLive,
    required this.onTap,
    this.minHeight,
    this.expandChild = false,
    required this.child,
  });

  @override
  State<TsurusLiveCardShell> createState() => _TsurusLiveCardShellState();
}

class _TsurusLiveCardShellState extends State<TsurusLiveCardShell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isLive = widget.isLive;

    final Color borderColor = isLive
        ? AppColors.primaryNeon.withValues(alpha: _isHovered ? 0.95 : 0.72)
        : _isHovered
            ? AppColors.dotaGold.withValues(alpha: 0.42)
            : AppColors.border.withValues(alpha: 0.80);

    final Color splashColor = (isLive ? AppColors.primaryNeon : AppColors.dotaGold)
        .withValues(alpha: 0.08);
    final Color highlightColor =
        (isLive ? AppColors.primaryNeon : AppColors.dotaGold)
            .withValues(alpha: 0.04);

    return RepaintBoundary(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            splashColor: splashColor,
            highlightColor: highlightColor,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              constraints: widget.minHeight != null
                  ? BoxConstraints(minHeight: widget.minHeight!)
                  : const BoxConstraints(),
              decoration: BoxDecoration(
                color: _isHovered
                    ? AppColors.surfaceHighlight.withValues(alpha: 0.55)
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: isLive ? 1.15 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: _isHovered ? 0.34 : 0.18),
                    blurRadius: _isHovered ? 14 : 6,
                    offset: Offset(0, _isHovered ? 4 : 2),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    top: -10,
                    width: 115,
                    height: 115,
                    child: IgnorePointer(
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/company_logo.jpg',
                          cacheWidth: 256,
                          opacity: const AlwaysStoppedAnimation(0.04),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  if (widget.expandChild)
                    Positioned.fill(child: widget.child)
                  else
                    widget.child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar circular padrão (`54px`) com borda neon e ponto indicador quando ao vivo.
class TsurusLiveAvatar extends StatelessWidget {
  final String? avatarUrl;
  final bool isLive;
  final double size;

  const TsurusLiveAvatar({
    super.key,
    required this.avatarUrl,
    required this.isLive,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.canvasSurface,
              border: Border.all(
                color: isLive
                    ? AppColors.primaryNeon
                    : AppColors.border.withValues(alpha: 0.9),
                width: isLive ? 1.4 : 1.0,
              ),
            ),
            child: ClipOval(
              child: AppAvatar.steamOrBrand(
                avatarUrl: avatarUrl,
                size: size,
              ),
            ),
          ),
          if (isLive)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryNeon,
                  border: Border.all(
                    color: AppColors.surface,
                    width: 2.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Rodapé padronizado (`36px`) alinhado ao `AppPlayerCard`:
/// - Esquerda: Dota ID copiável (`ID <dotaFriendId>`) ou `'Sem ID vinculado'`.
/// - Direita: `Steam ↗`, `OpenDota ↗` e `Perfil Tsurus`.
class TsurusLiveCardFooter extends StatelessWidget {
  final TsurusStreamerDto streamer;
  final VoidCallback onOpenProfile;

  const TsurusLiveCardFooter({
    super.key,
    required this.streamer,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final dotaId = streamer.effectiveDotaId;
    final steamUrl = streamer.computedSteamProfileUrl;
    final openDotaUrl = streamer.openDotaUrl;

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.42),
        border: Border(
          top: BorderSide(
            color: AppColors.border.withValues(alpha: 0.50),
            width: 0.85,
          ),
        ),
      ),
      child: Row(
        children: [
          if (dotaId != null)
            _DiscreteDotaIdCopyButton(id: dotaId)
          else
            Text(
              'Sem ID vinculado',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary.withValues(alpha: 0.45),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TsurusFooterLinkButton(
                    icon: Icons.sports_esports_rounded,
                    label: 'Steam',
                    showExternalArrow: true,
                    onTap: steamUrl != null
                        ? () => SafeUrlLauncher.open(
                              context,
                              steamUrl,
                              platformName: 'Steam',
                            )
                        : null,
                  ),
                  const SizedBox(width: 6),
                  _TsurusFooterLinkButton(
                    icon: Icons.bar_chart_rounded,
                    label: 'OpenDota',
                    showExternalArrow: true,
                    onTap: openDotaUrl != null
                        ? () => SafeUrlLauncher.open(
                              context,
                              openDotaUrl,
                              platformName: 'OpenDota',
                            )
                        : null,
                  ),
                  const SizedBox(width: 6),
                  _TsurusFooterLinkButton(
                    icon: Icons.person_rounded,
                    label: 'Perfil Tsurus',
                    onTap: onOpenProfile,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscreteDotaIdCopyButton extends StatefulWidget {
  final String id;

  const _DiscreteDotaIdCopyButton({required this.id});

  @override
  State<_DiscreteDotaIdCopyButton> createState() =>
      _DiscreteDotaIdCopyButtonState();
}

class _DiscreteDotaIdCopyButtonState extends State<_DiscreteDotaIdCopyButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fgColor = _hovered
        ? AppColors.dotaGoldLight
        : AppColors.textSecondary.withValues(alpha: 0.85);

    return Tooltip(
      message: 'Copiar Dota ID (${widget.id})',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: widget.id));
            AppFeedback.showSuccess(
              context,
              title: 'DOTA ID COPIADO',
              message:
                  'Dota ID (${widget.id}) copiado! Cole no jogo para adicionar.',
            );
          },
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _hovered
                  ? AppColors.dotaGold.withValues(alpha: 0.12)
                  : AppColors.canvasSurface.withValues(alpha: 0.50),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: _hovered
                    ? AppColors.dotaGold.withValues(alpha: 0.55)
                    : AppColors.border.withValues(alpha: 0.75),
                width: 0.85,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ID ${widget.id}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.content_copy_rounded,
                  size: 11,
                  color: fgColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Indicador compacto de métrica (`Online há Xm`, `N assistindo`).
class TsurusLiveMetricBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final FontWeight fontWeight;

  const TsurusLiveMetricBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.fontWeight = FontWeight.w600,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: fontWeight,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _TsurusFooterLinkButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool showExternalArrow;
  final VoidCallback? onTap;

  const _TsurusFooterLinkButton({
    required this.icon,
    required this.label,
    this.showExternalArrow = false,
    required this.onTap,
  });

  @override
  State<_TsurusFooterLinkButton> createState() =>
      _TsurusFooterLinkButtonState();
}

class _TsurusFooterLinkButtonState extends State<_TsurusFooterLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final fgColor = !enabled
        ? AppColors.textSecondary.withValues(alpha: 0.30)
        : _hovered
            ? AppColors.dotaGoldLight
            : AppColors.textSecondary.withValues(alpha: 0.85);

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: enabled ? (_) => setState(() => _hovered = false) : null,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: _hovered
                  ? AppColors.dotaGold.withValues(alpha: 0.12)
                  : AppColors.canvasSurface.withValues(alpha: 0.50),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: _hovered
                    ? AppColors.dotaGold.withValues(alpha: 0.55)
                    : AppColors.border.withValues(alpha: 0.75),
                width: 0.85,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 12, color: fgColor),
                const SizedBox(width: 4),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                    letterSpacing: 0.2,
                  ),
                ),
                if (widget.showExternalArrow) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.open_in_new_rounded, size: 10, color: fgColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
