import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../pro_matches/controllers/pro_matches_controller.dart';
import '../../tsurus_live/controllers/tsurus_live_controller.dart';

/// Modelo imutável de um cartão de navegação rápida da Página de Início.
class HomeDestination {
  final String title;
  final String description;
  final String ctaLabel;
  final String route;
  final IconData icon;
  final Color accentColor;
  final bool showLiveBadge;
  final String? backgroundAsset;
  final ValueListenable<int>? liveCountNotifier;

  const HomeDestination({
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.route,
    required this.icon,
    required this.accentColor,
    this.showLiveBadge = false,
    this.backgroundAsset,
    this.liveCountNotifier,
  });

  /// Destinos fixos do Modo Jogador exibidos na tela de Início (Torneios e Membros).
  static const List<HomeDestination> baseDestinations = [
    HomeDestination(
      title: 'Torneios',
      description:
          'Acompanhe chaves, tabelas de grupos, drafts em tempo real e resultados dos campeonatos da arena.',
      ctaLabel: 'Acessar Torneios',
      route: '/tournaments',
      icon: Icons.emoji_events_rounded,
      accentColor: AppColors.primaryNeon,
      backgroundAsset: 'assets/images/home_tournament_banner.png',
    ),
    HomeDestination(
      title: 'Membros',
      description:
          'Explore os jogadores cadastrados, confira medalhas de rank, funções preferidas e perfis competitivos.',
      ctaLabel: 'Ver Membros',
      route: '/members',
      icon: Icons.groups_rounded,
      accentColor: AppColors.dotaGold,
      backgroundAsset: 'assets/images/home_members_banner.png',
    ),
  ];

  /// 3º card padrão: Cenário Pro (quando não há streamers da comunidade ao vivo).
  static final HomeDestination proMatches = HomeDestination(
    title: 'Cenário Pro',
    description:
        'Acompanhe partidas oficiais de Majors e campeonatos Tier A do Dota 2 com transmissões ao vivo.',
    ctaLabel: 'Acompanhar Partidas',
    route: '/pro-matches',
    icon: Icons.live_tv_rounded,
    accentColor: AppColors.primaryNeon,
    showLiveBadge: true,
    backgroundAsset: 'assets/images/home_pro_matches_banner.png',
    liveCountNotifier: ProMatchesController.liveMatchesCountNotifier,
  );

  /// 3º card prioritário: Tsurus Live (assumido automaticamente quando há live da comunidade).
  static final HomeDestination tsurusLive = HomeDestination(
    title: 'Tsurus Live',
    description:
        'Acompanhe os streamers da comunidade ao vivo na Twitch com cobertura direta da arena.',
    ctaLabel: 'Assistir Tsurus Live',
    route: '/live',
    icon: Icons.sensors_rounded,
    accentColor: AppColors.primaryNeon,
    showLiveBadge: true,
    backgroundAsset: 'assets/images/home_tsurus_pro_matches_banner.png',
    liveCountNotifier: TsurusLiveController.liveCountNotifier,
  );

  /// Resolve os 3 cards oficiais dando prioridade ao Tsurus Live quando ativo.
  static List<HomeDestination> resolvePlayerDestinations({
    required int tsurusLiveCount,
  }) =>
      [
        ...baseDestinations,
        tsurusLiveCount > 0 ? tsurusLive : proMatches,
      ];
}
