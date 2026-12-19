import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../../models/tournament_awards_dto.dart';
import 'match_details/game_detail_dialog.dart';

enum _AwardsSubTab {
  podium('Pódio', Icons.emoji_events_rounded),
  records('Melhores do Campeonato', Icons.workspace_premium_rounded);

  final String label;
  final IconData icon;
  const _AwardsSubTab(this.label, this.icon);
}

/// Aba "Premiações" exibida em torneios finalizados (`GET /api/v1/tournaments/{id}/awards`).
/// Dividida em duas sub-abas: Pódio e Melhores do Campeonato.
class TournamentAwardsTab extends StatefulWidget {
  final TournamentAwardsDto? awards;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  const TournamentAwardsTab({
    super.key,
    required this.awards,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  State<TournamentAwardsTab> createState() => _TournamentAwardsTabState();
}

class _TournamentAwardsTabState extends State<TournamentAwardsTab> {
  _AwardsSubTab _selectedSubTab = _AwardsSubTab.podium;
  final GlobalKey _tabTopKey = GlobalKey();
  bool _hasAutoScrolled = false;

  void _scrollToSection() {
    final targetContext = _tabTopKey.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  void _scheduleInitialScroll() {
    if (_hasAutoScrolled) return;
    _hasAutoScrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToSection();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.awards == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(
          child: AppLoadingState(
            message: 'Carregando premiações e recordes da edição...',
          ),
        ),
      );
    }

    if (widget.errorMessage != null && widget.awards == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao Carregar Premiações',
            message: widget.errorMessage!,
            actionLabel: 'Tentar Novamente',
            onActionPressed: widget.onRetry,
          ),
        ),
      );
    }

    final data = widget.awards;
    if (data == null) {
      return const SizedBox.shrink();
    }

    _scheduleInitialScroll();
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Column(
      key: _tabTopKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppNavTabBar<_AwardsSubTab>(
          selectedValue: _selectedSubTab,
          onSelect: (tab) {
            setState(() => _selectedSubTab = tab);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _scrollToSection();
            });
          },
          compactPrefixIcon: Icons.emoji_events_rounded,
          tabs: [
            AppNavTabData<_AwardsSubTab>(
              value: _AwardsSubTab.podium,
              label: _AwardsSubTab.podium.label,
              icon: _AwardsSubTab.podium.icon,
            ),
            AppNavTabData<_AwardsSubTab>(
              value: _AwardsSubTab.records,
              label: _AwardsSubTab.records.label,
              icon: _AwardsSubTab.records.icon,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_selectedSubTab == _AwardsSubTab.podium)
          _PodiumSection(podium: data.podium, isWide: isWide)
        else
          _EditionRecordsSection(
            records: data.editionRecords,
            tournamentName: data.tournamentName,
            isWide: isWide,
          ),
      ],
    );
  }
}

class _PodiumSection extends StatelessWidget {
  final List<TournamentPodiumEntryDto> podium;
  final bool isWide;

  const _PodiumSection({required this.podium, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final sorted = [...podium]..sort((a, b) => a.rank.compareTo(b.rank));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'PÓDIO OFICIAL',
        ),
        const SizedBox(height: 12),
        if (sorted.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Nenhum pódio registrado para esta edição.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
          )
        else if (isWide && sorted.length > 1)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < sorted.length; i++) ...[
                  if (i > 0) const SizedBox(width: 14),
                  Expanded(
                    child: _PodiumEntryCard(entry: sorted[i]),
                  ),
                ],
              ],
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < sorted.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _PodiumEntryCard(entry: sorted[i]),
              ],
            ],
          ),
      ],
    );
  }
}

class _EditionRecordsSection extends StatelessWidget {
  final List<TournamentEditionAwardDto> records;
  final String tournamentName;
  final bool isWide;

  const _EditionRecordsSection({
    required this.records,
    required this.tournamentName,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'MELHORES DO CAMPEONATO',
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Nenhum recorde de replay registrado nesta edição.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 2 : 1,
              mainAxisExtent: 126,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: records.length,
            itemBuilder: (context, index) => _EditionRecordCard(
              record: records[index],
              tournamentName: tournamentName,
            ),
          ),
      ],
    );
  }
}

class _PodiumEntryCard extends StatelessWidget {
  final TournamentPodiumEntryDto entry;

  const _PodiumEntryCard({required this.entry});

  Color get _accentColor {
    if (entry.isChampion) return AppColors.dotaGold;
    if (entry.isRunnerUp) return AppColors.secondary;
    if (entry.isThirdPlace) return AppColors.primaryNeon;
    if (entry.isFourthPlace) return AppColors.dotaRoleFlex;
    return AppColors.borderHighlight;
  }

  double get _borderAlpha {
    if (entry.isChampion) return 0.72;
    if (entry.isRunnerUp) return 0.48;
    if (entry.isThirdPlace) return 0.52;
    if (entry.isFourthPlace) return 0.48;
    return 0.45;
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = _accentColor;
    final startersPool =
        entry.players.where((p) => !p.isReserve).toList(growable: false);
    final reserves =
        entry.players.where((p) => p.isReserve).toList(growable: false);

    TournamentPodiumPlayerDto? captain;
    final otherStarters = <TournamentPodiumPlayerDto>[];
    if (startersPool.isNotEmpty) {
      captain = startersPool.firstWhere(
        (p) => p.isCaptain,
        orElse: () => startersPool.first,
      );
      for (final p in startersPool) {
        if (!identical(p, captain)) {
          otherStarters.add(p);
        }
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: accentColor.withValues(alpha: _borderAlpha),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(
                  entry.isChampion
                      ? Icons.emoji_events_rounded
                      : entry.isRunnerUp
                          ? Icons.military_tech_rounded
                          : Icons.workspace_premium_rounded,
                  size: 20,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.teamName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: entry.isChampion
                        ? AppColors.dotaGold
                        : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              AppBadge(
                label: entry.placementLabel,
                customColor: accentColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Slot 1: Capitão
          _PodiumSlotTile(
            slotIndex: 1,
            isCaptainSlot: true,
            isReserveSlot: false,
            player: captain,
            emptyLabel: 'Vaga Capitão — Sem jogador',
          ),
          // Slots 2 a 5: Titulares
          for (int i = 0; i < 4; i++) ...[
            const SizedBox(height: 6),
            _PodiumSlotTile(
              slotIndex: i + 2,
              isCaptainSlot: false,
              isReserveSlot: false,
              player: i < otherStarters.length ? otherStarters[i] : null,
              emptyLabel: 'Vaga Titular #${i + 2} — Sem jogador',
            ),
          ],
          // Divisória RESERVAS
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                const Expanded(child: AppDivider.subtle()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'RESERVAS',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.feedbackInfo.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                const Expanded(child: AppDivider.subtle()),
              ],
            ),
          ),
          // Slots 6 e 7: Reservas
          for (int r = 0; r < 2; r++) ...[
            if (r > 0) const SizedBox(height: 6),
            _PodiumSlotTile(
              slotIndex: 6 + r,
              isCaptainSlot: false,
              isReserveSlot: true,
              player: r < reserves.length ? reserves[r] : null,
              emptyLabel: 'Vaga Reserva #${r + 1} — Sem reserva',
            ),
          ],
        ],
      ),
    );
  }
}

class _PodiumSlotTile extends StatelessWidget {
  final int slotIndex;
  final bool isCaptainSlot;
  final bool isReserveSlot;
  final TournamentPodiumPlayerDto? player;
  final String emptyLabel;

  const _PodiumSlotTile({
    required this.slotIndex,
    required this.isCaptainSlot,
    required this.isReserveSlot,
    required this.player,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = player;
    final hasPlayer = p != null;

    final Color borderColor = isCaptainSlot && hasPlayer
        ? AppColors.dotaGold.withValues(alpha: 0.55)
        : hasPlayer
            ? AppColors.border.withValues(alpha: 0.75)
            : AppColors.border.withValues(alpha: 0.25);

    final Color badgeColor = isCaptainSlot
        ? AppColors.dotaGold
        : isReserveSlot
            ? AppColors.feedbackInfo
            : AppColors.textSecondary;

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: hasPlayer
            ? AppColors.canvasSurface
            : AppColors.canvasSurface.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: hasPlayer ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: badgeColor.withValues(alpha: hasPlayer ? 0.45 : 0.18),
                width: 0.7,
              ),
            ),
            child: isCaptainSlot
                ? Icon(
                    Icons.star_rounded,
                    size: 13,
                    color: badgeColor.withValues(alpha: hasPlayer ? 1.0 : 0.4),
                  )
                : Text(
                    '#$slotIndex',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color:
                          badgeColor.withValues(alpha: hasPlayer ? 0.95 : 0.45),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          if (hasPlayer) ...[
            AppAvatar(
              radius: 12,
              imageUrl: p.avatarUrl,
              name: p.name,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                p.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else ...[
            Icon(
              Icons.shield_outlined,
              size: 14,
              color: AppColors.textSecondary.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                emptyLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditionRecordCard extends StatelessWidget {
  final TournamentEditionAwardDto record;
  final String tournamentName;

  const _EditionRecordCard({
    required this.record,
    required this.tournamentName,
  });

  @override
  Widget build(BuildContext context) {
    final heroAsset = record.heroHorizontalAsset;
    final canOpenMatch = record.matchSeriesId.trim().isNotEmpty;
    final teamName = record.teamName.trim();

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: AppColors.dotaGold.withValues(alpha: 0.35),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: canOpenMatch
                ? () => GameDetailDialog.show(
                      context,
                      matchSeriesId: record.matchSeriesId,
                      initialGameNumber:
                          record.gameNumber > 0 ? record.gameNumber : 1,
                      tournamentName: tournamentName,
                    )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Faixa superior mais escura para manter a divisão nítida mesmo no hover
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 11, 16, 10),
                  decoration: BoxDecoration(
                    color: AppColors.canvasSurface.withValues(alpha: 0.75),
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.border.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          record.title.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: AppColors.dotaGold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        record.displayValue.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: AppColors.dotaGold,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Corpo: Herói + Jogador & Time discreto + Seta à direita
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 86,
                            height: 48,
                            color: AppColors.canvasSurface,
                            child: heroAsset != null
                                ? Image.asset(
                                    heroAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.workspace_premium_rounded,
                                      color: AppColors.dotaGold,
                                      size: 22,
                                    ),
                                  )
                                : const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: AppColors.dotaGold,
                                    size: 22,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Flexible(
                                    child: Text(
                                      record.playerName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (teamName.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '• $teamName',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                record.resolvedHeroName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (canOpenMatch) ...[
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.dotaGoldLight,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
