import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/safe_url_launcher.dart';
import '../../auth/presentation/twitch_config_dialog.dart';
import '../controllers/tsurus_live_controller.dart';
import '../models/tsurus_live_dto.dart';
import 'widgets/tsurus_live_header_bar.dart';
import 'widgets/tsurus_live_now_card.dart';
import 'widgets/tsurus_streamer_card.dart';

/// Tela oficial da aba **Tsurus Live** (Live Now & Streamers).
/// - **Live Now**: cards horizontais em largura total no DNA visual do `AppPlayerCard`.
/// - **Streamers**: grid responsivo de cards com status ao vivo/última live e atalhos para Twitch e Perfil Tsurus.
class TsurusLiveScreen extends StatefulWidget {
  const TsurusLiveScreen({super.key});

  @override
  State<TsurusLiveScreen> createState() => _TsurusLiveScreenState();
}

class _TsurusLiveScreenState extends State<TsurusLiveScreen> {
  static const double _streamerCardHeight = 152.0;

  late final TsurusLiveController _controller;
  late final ScrollController _scrollController;
  final ValueNotifier<bool> _isScrolledNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _controller = TsurusLiveController();
    _scrollController = ScrollController()..addListener(_handleScroll);
    _controller.fetchOverview();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final scrolled = _scrollController.offset > 8.0;
    if (_isScrolledNotifier.value != scrolled) {
      _isScrolledNotifier.value = scrolled;
    }
  }

  Future<void> _onRefresh() => _controller.fetchOverview(force: true);

  void _openTwitch(TsurusStreamerDto streamer) {
    SafeUrlLauncher.open(
      context,
      streamer.twitchChannelUrl,
      platformName: 'Twitch',
    );
  }

  void _openPlayerProfile(TsurusStreamerDto streamer) {
    context.push(streamer.profileRoute);
  }

  Future<void> _openTwitchLinkDialog() async {
    final profile = await TokenStorage.getUserProfile();
    if (!mounted) return;
    final changed = await TwitchConfigDialog.show(
      context,
      currentProfile: profile,
    );
    if (changed == true && mounted) {
      await _controller.fetchOverview(force: true);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _isScrolledNotifier.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = AppPageLayout.horizontalPadding(context);
    final double availableWidth = AppPageLayout.availableWidth(context);
    final int crossAxisCount =
        availableWidth < 680 ? 1 : (availableWidth < 1080 ? 2 : 3);
    const double crossAxisSpacing = 16.0;
    const double mainAxisSpacing = 12.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final overview = _controller.overview;
          final streamers = _controller.visibleStreamers;
          final isLiveTab = _controller.activeTab == TsurusLiveTab.liveNow;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: _isScrolledNotifier,
                builder: (context, isScrolled, _) {
                  return AppPageStickyBar(
                    isScrolled: isScrolled,
                    horizontalPadding: horizontalPadding,
                    child: TsurusLiveHeaderBar(
                      controller: _controller,
                      onRefresh: _onRefresh,
                    ),
                  );
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  color: AppColors.primaryNeon,
                  backgroundColor: AppColors.surface,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (_controller.isLoading && overview == null)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: AppLoadingState(
                              message:
                                  'Carregando streamers da comunidade...',
                            ),
                          ),
                        )
                      else if (_controller.errorMessage != null &&
                          overview == null)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: AppEmptyState(
                              icon: Icons.error_outline_rounded,
                              title: 'Não foi possível carregar',
                              message: _controller.errorMessage!,
                              actionLabel: 'Tentar Novamente',
                              onActionPressed: _onRefresh,
                            ),
                          ),
                        )
                      else ...[
                        if (_controller.showNotConfiguredNotice)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                18,
                                horizontalPadding,
                                0,
                              ),
                              child: AppStatusBanner(
                                icon: Icons.info_outline_rounded,
                                accentColor: AppColors.dotaGold,
                                prefixLabel:
                                    'DETECÇÃO AUTOMÁTICA INDISPONÍVEL: ',
                                message:
                                    'O status ao vivo aguarda configuração da Twitch API no servidor. A aba Streamers continua 100% funcional.',
                                trailing: AppButton.outline(
                                  text: 'Ver Streamers',
                                  size: AppButtonSize.small,
                                  customColor: AppColors.dotaGold,
                                  onPressed: () => _controller
                                      .setTab(TsurusLiveTab.streamers),
                                ),
                              ),
                            ),
                          ),
                        if (streamers.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(child: _buildEmptyState()),
                          )
                        else ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                18,
                                horizontalPadding,
                                14,
                              ),
                              child: AppSectionHeader(
                                title: isLiveTab
                                    ? 'AO VIVO NA COMUNIDADE'
                                    : 'STREAMERS DA COMUNIDADE',
                                countLabel:
                                    '${streamers.length} ${streamers.length == 1 ? "canal" : "canais"}',
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              0,
                              horizontalPadding,
                              32,
                            ),
                            sliver: isLiveTab
                                ? SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final streamer = streamers[index];
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: mainAxisSpacing,
                                          ),
                                          child: TsurusLiveNowCard(
                                            streamer: streamer,
                                            onOpenTwitch: () =>
                                                _openTwitch(streamer),
                                            onOpenProfile: () =>
                                                _openPlayerProfile(streamer),
                                          ),
                                        );
                                      },
                                      childCount: streamers.length,
                                    ),
                                  )
                                : (crossAxisCount == 1
                                    ? SliverList(
                                        delegate: SliverChildBuilderDelegate(
                                          (context, index) {
                                            final streamer = streamers[index];
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: mainAxisSpacing,
                                              ),
                                              child: SizedBox(
                                                height: _streamerCardHeight,
                                                child: TsurusStreamerCard(
                                                  streamer: streamer,
                                                  onOpenTwitch: () =>
                                                      _openTwitch(streamer),
                                                  onOpenProfile: () =>
                                                      _openPlayerProfile(
                                                          streamer),
                                                ),
                                              ),
                                            );
                                          },
                                          childCount: streamers.length,
                                        ),
                                      )
                                    : SliverGrid(
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: crossAxisCount,
                                          mainAxisExtent: _streamerCardHeight,
                                          crossAxisSpacing: crossAxisSpacing,
                                          mainAxisSpacing: mainAxisSpacing,
                                        ),
                                        delegate: SliverChildBuilderDelegate(
                                          (context, index) {
                                            final streamer = streamers[index];
                                            return TsurusStreamerCard(
                                              streamer: streamer,
                                              onOpenTwitch: () =>
                                                  _openTwitch(streamer),
                                              onOpenProfile: () =>
                                                  _openPlayerProfile(streamer),
                                            );
                                          },
                                          childCount: streamers.length,
                                        ),
                                      )),
                          ),
                        ],
                      ],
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

  Widget _buildEmptyState() {
    if (_controller.hasActiveSearch) {
      return AppEmptyState(
        icon: Icons.person_search_rounded,
        title: 'Nenhum Streamer Encontrado',
        message: 'Nenhum canal corresponde à busca "${_controller.searchQuery}".',
        actionLabel: 'Limpar Busca',
        onActionPressed: _controller.clearSearch,
      );
    }

    if (_controller.activeTab == TsurusLiveTab.liveNow) {
      return AppEmptyState(
        icon: Icons.sensors_off_rounded,
        title: 'Ninguém Ao Vivo Agora',
        message: _controller.totalStreamers > 0
            ? 'Nenhum streamer da comunidade está transmitindo no momento. Explore todos os canais na aba Streamers.'
            : 'Nenhum membro vinculou um canal da Twitch ainda.',
        actionLabel: _controller.totalStreamers > 0
            ? 'Ver Todos os Streamers'
            : 'Vincular Minha Twitch',
        onActionPressed: _controller.totalStreamers > 0
            ? () => _controller.setTab(TsurusLiveTab.streamers)
            : _openTwitchLinkDialog,
      );
    }

    return AppEmptyState(
      icon: Icons.live_tv_rounded,
      title: 'Nenhum Streamer Vinculado',
      message:
          'Os membros que vincularem seus canais da Twitch nas configurações da conta aparecerão aqui.',
      actionLabel: 'Vincular Minha Twitch',
      onActionPressed: _openTwitchLinkDialog,
    );
  }
}
