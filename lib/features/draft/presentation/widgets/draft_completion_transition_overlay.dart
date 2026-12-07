import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/draft_team_dto.dart';
import 'draft_transition_team_card.dart';

/// Overlay exibido exclusivamente na primeira conclusão do Draft.
/// Usa o fundo oficial do Tsurus e apresenta cada equipe consolidada uma por
/// vez (~3,5s por card) antes de navegar para a aba de equipes do campeonato.
class DraftCompletionTransitionOverlay extends StatefulWidget {
  final String tournamentName;
  final List<DraftTeamDto> teams;
  final VoidCallback onFinished;

  const DraftCompletionTransitionOverlay({
    super.key,
    required this.tournamentName,
    required this.teams,
    required this.onFinished,
  });

  @override
  State<DraftCompletionTransitionOverlay> createState() =>
      _DraftCompletionTransitionOverlayState();
}

class _DraftCompletionTransitionOverlayState
    extends State<DraftCompletionTransitionOverlay>
    with SingleTickerProviderStateMixin {
  static const Duration _teamDisplayDuration = Duration(milliseconds: 3500);

  late final AnimationController _progressController;
  Timer? _advanceTimer;
  int _currentIndex = 0;
  bool _hasFinished = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: _teamDisplayDuration,
    );

    if (widget.teams.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _startTeamStep();
    }
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  void _startTeamStep() {
    _advanceTimer?.cancel();
    _progressController.forward(from: 0);
    _advanceTimer = Timer(_teamDisplayDuration, _handleNextTeam);
  }

  void _handleNextTeam() {
    if (!mounted || _hasFinished) return;
    if (_currentIndex + 1 < widget.teams.length) {
      setState(() => _currentIndex++);
      _startTeamStep();
    } else {
      _finish();
    }
  }

  void _finish() {
    if (_hasFinished || !mounted) return;
    _hasFinished = true;
    _advanceTimer?.cancel();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teams.isEmpty) return const SizedBox.shrink();
    final currentTeam = widget.teams[_currentIndex];

    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildTsurusBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      _buildAnimatedTeamCard(currentTeam),
                      const SizedBox(height: 16),
                      _buildProgressDots(),
                      const SizedBox(height: 14),
                      AppButton(
                        text: 'PULAR TRANSIÇÃO',
                        icon: Icons.skip_next_rounded,
                        size: AppButtonSize.medium,
                        variant: AppButtonVariant.ghost,
                        onPressed: _finish,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTsurusBackground() {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1920),
            child: SizedBox.expand(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/auth_background.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.medium,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          AppColors.background.withValues(alpha: 0.72),
                          AppColors.background.withValues(alpha: 0.92),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedTeamCard(DraftTeamDto currentTeam) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInBack,
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == ValueKey<String>(currentTeam.id);
        final beginScale = isIncoming ? 0.92 : 0.88;
        final beginOffset =
            isIncoming ? const Offset(0, 0.08) : const Offset(0, -0.14);

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: beginScale, end: 1.0).animate(animation),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: DraftTransitionTeamCard(
        key: ValueKey<String>(currentTeam.id),
        team: currentTeam,
        progressAnimation: _progressController,
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.dotaGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.dotaGold.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.dotaGold,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'DRAFT CONCLUÍDO • O TORNEIO VAI COMEÇAR',
                style: AppText.badgeText(
                  color: AppColors.dotaGoldLight,
                  fontSize: 11.5,
                ).copyWith(letterSpacing: 1.0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.tournamentName.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.h2.copyWith(
            color: AppColors.onBackground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressDots() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.teams.length, (index) {
            final isActive = index == _currentIndex;
            final isDone = index < _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 26 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.dotaGold
                    : isDone
                        ? AppColors.primary
                        : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          'Equipe ${_currentIndex + 1} de ${widget.teams.length} • Enviando para o campeonato...',
          style: AppText.bodySmall.copyWith(color: AppColors.onSurface),
        ),
      ],
    );
  }
}
