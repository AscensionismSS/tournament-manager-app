import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/theme/theme.dart';
import '../controllers/tournaments_controller.dart';
import '../models/tournament_status.dart';
import '../models/tournament_summary_dto.dart';
import 'widgets/tournaments_filter_bar.dart';

/// Tela oficial de Torneios do Modo Jogador (SRP & Dumb UI).
/// Lista os campeonatos em cards ([AppTournamentCard]) organizados por abas
/// (Em Andamento, Inscrições Abertas, Concluídos, Todos) com busca e sub-filtro de fase.
class TournamentsScreen extends StatefulWidget {
  const TournamentsScreen({super.key});

  @override
  State<TournamentsScreen> createState() => _TournamentsScreenState();
}

class _TournamentsScreenState extends State<TournamentsScreen> {
  late final TournamentsController _controller;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _controller = TournamentsController();
    _controller.fetchTournaments();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final currentScroll = _scrollController.position.pixels;
    final scrolledNow = currentScroll > 6.0;
    if (_isScrolled != scrolledNow && mounted) {
      setState(() {
        _isScrolled = scrolledNow;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onOpenTournament(TournamentSummaryDto tournament) {
    context.go('/tournaments/${tournament.id}/overview');
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = AppPageLayout.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Barra de Busca, Abas e Sub-filtro Fixa no Topo (Sticky Header Canônico)
              AppPageStickyBar(
                isScrolled: _isScrolled,
                horizontalPadding: horizontalPadding,
                child: TournamentsFilterBar(controller: _controller),
              ),

              // 2. Área Rolável de Campeonatos
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.fetchTournaments,
                  color: AppColors.primaryNeon,
                  backgroundColor: AppColors.surface,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: _buildBodySlivers(horizontalPadding),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildBodySlivers(double horizontalPadding) {
    if (_controller.isLoading && _controller.tournaments.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: AppLoadingState(
              message: 'Carregando campeonatos da arena...',
            ),
          ),
        ),
      ];
    }

    if (_controller.errorMessage != null && _controller.tournaments.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Não foi possível carregar',
              message: _controller.errorMessage!,
              actionLabel: 'Tentar Novamente',
              onActionPressed: _controller.fetchTournaments,
            ),
          ),
        ),
      ];
    }

    if (_controller.filteredTournaments.isEmpty) {
      return [_buildEmptySliver()];
    }

    if (_controller.selectedTab == TournamentListTab.all) {
      return _buildAllTabSections(horizontalPadding);
    }

    return [
      const SliverToBoxAdapter(
        child: SizedBox(height: 18),
      ),
      _buildTournamentsSliver(
        items: _controller.filteredTournaments,
        horizontalPadding: horizontalPadding,
        bottomPadding: 32,
      ),
    ];
  }

  Widget _buildEmptySliver() {
    final tab = _controller.selectedTab;
    final bool hasFilters = _controller.hasActiveFilters;
    final bool canResetToAll = !hasFilters && tab != TournamentListTab.all;

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: AppEmptyState(
          icon: Icons.emoji_events_outlined,
          title: hasFilters ? 'Nenhum Campeonato Encontrado' : tab.emptyTitle,
          message: hasFilters
              ? 'Nenhum torneio corresponde aos filtros ou busca informados.'
              : tab.emptyMessage,
          actionLabel: hasFilters
              ? 'Limpar Filtros'
              : (canResetToAll ? 'Ver Todos' : null),
          onActionPressed: hasFilters
              ? _controller.clearFilters
              : (canResetToAll ? _controller.resetToAll : null),
        ),
      ),
    );
  }

  List<Widget> _buildAllTabSections(double horizontalPadding) {
    final sections = <({String title, List<TournamentSummaryDto> items})>[
      if (_controller.inProgressTournaments.isNotEmpty)
        (
          title: TournamentListTab.inProgress.sectionTitle,
          items: _controller.inProgressTournaments,
        ),
      if (_controller.openRegistrationTournaments.isNotEmpty)
        (
          title: TournamentListTab.registrationOpen.sectionTitle,
          items: _controller.openRegistrationTournaments,
        ),
      if (_controller.finishedTournaments.isNotEmpty)
        (
          title: TournamentListTab.completed.sectionTitle,
          items: _controller.finishedTournaments,
        ),
    ];

    final slivers = <Widget>[];
    for (int i = 0; i < sections.length; i++) {
      final section = sections[i];
      final bool isFirst = i == 0;
      final bool isLast = i == sections.length - 1;

      if (!isFirst) {
        slivers.add(
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                10,
                horizontalPadding,
                20,
              ),
              child: const AppDivider.neon(),
            ),
          ),
        );
      }

      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isFirst ? 18 : 4,
              horizontalPadding,
              14,
            ),
            child: AppSectionHeader(
              title: section.title,
              countLabel: _countLabel(section.items.length),
            ),
          ),
        ),
      );

      slivers.add(
        _buildTournamentsSliver(
          items: section.items,
          horizontalPadding: horizontalPadding,
          bottomPadding: isLast ? 32 : 12,
        ),
      );
    }

    return slivers;
  }

  String _countLabel(int count) =>
      '$count ${count == 1 ? "torneio" : "torneios"}';

  Widget _buildTournamentsSliver({
    required List<TournamentSummaryDto> items,
    required double horizontalPadding,
    required double bottomPadding,
  }) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        0,
        horizontalPadding,
        bottomPadding,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final tournament = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: AppTournamentCard(
                tournament: tournament,
                onTap: () => _onOpenTournament(tournament),
              ),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}
