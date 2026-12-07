import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/theme/theme.dart';
import '../../tournaments/presentation/widgets/match_details/game_detail_dialog.dart';
import '../controllers/player_stats_controller.dart';
import '../models/player_profile_summary_dto.dart';
import 'widgets/player_overview_tab.dart';
import 'widgets/player_profile_header.dart';
import 'widgets/player_titles_tab.dart';

/// Tela orquestradora de Perfil e Estatísticas Competitivas do Jogador (SRP & Dumb UI).
class PlayerStatsScreen extends StatefulWidget {
  final String playerNick;
  final PlayerStatsTab initialTab;

  const PlayerStatsScreen({
    super.key,
    required this.playerNick,
    this.initialTab = PlayerStatsTab.overview,
  });

  @override
  State<PlayerStatsScreen> createState() => _PlayerStatsScreenState();
}

class _PlayerStatsScreenState extends State<PlayerStatsScreen> {
  late final PlayerStatsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PlayerStatsController(
      playerNick: widget.playerNick,
      initialTab: widget.initialTab,
    );
    _controller.initialize();
  }

  @override
  void didUpdateWidget(covariant PlayerStatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab &&
        _controller.activeTab != widget.initialTab) {
      _controller.setActiveTab(widget.initialTab);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncTabToUrl(PlayerStatsTab tab) {
    _controller.setActiveTab(tab);
    final basePath = widget.playerNick == 'me'
        ? '/profile'
        : '/players/${Uri.encodeComponent(widget.playerNick)}';
    context.go('$basePath?tab=${tab.slug}');
  }

  Future<void> _handleOpenMatch(
    ({String matchSeriesId, int gameNumber, String tournamentName}) target,
  ) async {
    final series = await _controller.fetchMatchSeries(target.matchSeriesId);
    if (!mounted) return;
    if (series == null) {
      AppFeedback.showError(
        context,
        message: 'Não foi possível carregar os detalhes desta partida.',
      );
      return;
    }
    await GameDetailDialog.show(
      context,
      series: series,
      initialGameNumber: target.gameNumber,
      tournamentName: target.tournamentName,
    );
  }

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/members');
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = AppPageLayout.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          // 1. Estado 404 (jogador inexistente ou desativado)
          if (_controller.isNotFound) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: AppEmptyState(
                  icon: Icons.person_off_rounded,
                  title: 'Perfil Indisponível',
                  message:
                      'Perfil indisponível — jogador desativado ou não encontrado.',
                  actionLabel: 'Voltar',
                  actionIcon: Icons.arrow_back_rounded,
                  onActionPressed: _navigateBack,
                ),
              ),
            );
          }

          // 2. Loading inicial
          if (_controller.isLoadingStats && _controller.stats == null) {
            return const Center(
              child: AppLoadingState(
                message: 'Carregando estatísticas do jogador...',
              ),
            );
          }

          // 3. Erro genérico
          if (_controller.statsError != null && _controller.stats == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: AppEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Não Foi Possível Carregar',
                  message: _controller.statsError!,
                  actionLabel: 'Tentar Novamente',
                  onActionPressed: _controller.initialize,
                ),
              ),
            );
          }

          final stats = _controller.stats;
          final profile = _controller.profile;
          if (stats == null || profile == null) {
            return const SizedBox.shrink();
          }

          return RefreshIndicator(
            onRefresh: _controller.initialize,
            color: AppColors.primaryNeon,
            backgroundColor: AppColors.surface,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                20,
                horizontalPadding,
                32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppPageLayout.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cabeçalho Fixo do Perfil + Abas
                      PlayerProfileHeader(
                        profile: profile,
                        summary: stats.summary,
                        activeTab: _controller.activeTab,
                        onTabChanged: _syncTabToUrl,
                        isMe: widget.playerNick == 'me',
                      ),
                      const SizedBox(height: 16),

                      // Conteúdo da Aba Ativa
                      switch (_controller.activeTab) {
                        PlayerStatsTab.overview => PlayerOverviewTab(
                            stats: stats,
                            matchesPage: _controller.matchesPage,
                            selectedTournamentId:
                                _controller.selectedTournamentId,
                            selectedHeroId: _controller.selectedHeroId,
                            selectedResult: _controller.selectedResult,
                            includeWalkovers: _controller.includeWalkovers,
                            includeManual: _controller.includeManual,
                            isLoadingMatches: _controller.isLoadingMatches,
                            matchesError: _controller.matchesError,
                            onTournamentChanged:
                                _controller.setTournamentFilter,
                            onHeroChanged: _controller.filterByHero,
                            onResultChanged: _controller.setResultFilter,
                            onIncludeWalkoversChanged:
                                _controller.setIncludeWalkovers,
                            onIncludeManualChanged:
                                _controller.setIncludeManual,
                            onClearFilters: _controller.clearMatchFilters,
                            onPageChanged: (page) =>
                                _controller.fetchMatches(page: page),
                            onOpenMatch: _handleOpenMatch,
                            onRetryMatches: _controller.fetchMatches,
                          ),
                        PlayerStatsTab.titles => PlayerTitlesTab(
                            titlesData: _controller.titles,
                            isLoading: _controller.isLoadingTitles,
                            errorMessage: _controller.titlesError,
                            onRetry: _controller.fetchTitles,
                          ),
                      },
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
