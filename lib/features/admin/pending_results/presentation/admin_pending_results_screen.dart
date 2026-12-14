import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';
import '../controllers/admin_pending_results_controller.dart';
import '../models/pending_replay_submission_dto.dart';
import 'pending_results_dialogs.dart';
import 'widgets/pending_result_mobile_card.dart';
import 'widgets/pending_results_filter_bar.dart';
import 'widgets/pending_results_table.dart';

/// Tela administrativa para moderação de Replays enviados por Capitães (Orquestrador Enxuto & Dumb UI).
class AdminPendingResultsScreen extends StatefulWidget {
  const AdminPendingResultsScreen({super.key});

  @override
  State<AdminPendingResultsScreen> createState() =>
      _AdminPendingResultsScreenState();
}

class _AdminPendingResultsScreenState extends State<AdminPendingResultsScreen> {
  late final AdminPendingResultsController _controller;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _controller = AdminPendingResultsController();
    _controller.fetchSubmissions();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final scrolled = _scrollController.offset > 8.0;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onApprove(PendingReplaySubmissionDto item) =>
      PendingResultsDialogs.approve(context, _controller, item);

  void _onReject(PendingReplaySubmissionDto item) =>
      PendingResultsDialogs.reject(context, _controller, item);

  void _onOpenTournament(PendingReplaySubmissionDto item) {
    if (item.tournamentId.isEmpty) return;
    context.go('/tournaments/${item.tournamentId}/matches?from=admin');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 900;
    final horizontalPadding = AppPageLayout.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final items = _controller.filteredSubmissions;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Barra Fixa de Busca e Filtros (Padrão MembersFilterBar)
              AppPageStickyBar(
                isScrolled: _isScrolled,
                horizontalPadding: horizontalPadding,
                child: PendingResultsFilterBar(controller: _controller),
              ),

              // 2. Lista de Submissões Pendentes / Revisadas
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.fetchSubmissions,
                  color: AppColors.primaryNeon,
                  backgroundColor: AppColors.surface,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      if (_controller.isLoading &&
                          _controller.submissions.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: AppLoadingState(
                              message: 'Carregando pendências de resultado...',
                            ),
                          ),
                        )
                      else if (_controller.error != null &&
                          _controller.submissions.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: AppEmptyState(
                              icon: Icons.error_outline_rounded,
                              title: 'Erro ao carregar pendências',
                              message: _controller.error!,
                              actionLabel: 'Tentar Novamente',
                              onActionPressed: _controller.fetchSubmissions,
                            ),
                          ),
                        )
                      else if (items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: AppEmptyState(
                              icon: Icons.fact_check_outlined,
                              title: _controller.hasActiveFilters
                                  ? 'Nenhuma submissão encontrada'
                                  : 'Nenhuma pendência de resultado',
                              message: _controller.hasActiveFilters
                                  ? 'Nenhum registro corresponde aos filtros aplicados.'
                                  : 'Todos os replays enviados por capitães já foram revisados.',
                              actionLabel: _controller.hasActiveFilters
                                  ? 'Limpar Filtros'
                                  : null,
                              onActionPressed: _controller.hasActiveFilters
                                  ? _controller.clearFilters
                                  : null,
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            0,
                            horizontalPadding,
                            32,
                          ),
                          sliver: isMobile
                              ? SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final item = items[index];
                                      return PendingResultMobileCard(
                                        item: item,
                                        isProcessing:
                                            _controller.processingSubmissionId ==
                                                item.id,
                                        onApprove: _onApprove,
                                        onReject: _onReject,
                                        onOpenTournament: _onOpenTournament,
                                      );
                                    },
                                    childCount: items.length,
                                  ),
                                )
                              : SliverToBoxAdapter(
                                  child: PendingResultsTable(
                                    submissions: items,
                                    processingSubmissionId:
                                        _controller.processingSubmissionId,
                                    onApprove: _onApprove,
                                    onReject: _onReject,
                                    onOpenTournament: _onOpenTournament,
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
