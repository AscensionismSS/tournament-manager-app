import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Modelo imutável de um cartão de navegação rápida da Página de Início.
class HomeDestination {
  final String title;
  final String description;
  final String ctaLabel;
  final String route;
  final IconData icon;
  final Color accentColor;
  final bool showLiveBadge;

  const HomeDestination({
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.route,
    required this.icon,
    required this.accentColor,
    this.showLiveBadge = false,
  });

  /// Destinos oficiais do Modo Jogador exibidos na tela de Início.
  static const List<HomeDestination> playerDestinations = [
    HomeDestination(
      title: 'Torneios',
      description:
          'Acompanhe chaves, tabelas de grupos, drafts em tempo real e resultados dos campeonatos da arena.',
      ctaLabel: 'Acessar Torneios',
      route: '/tournaments',
      icon: Icons.emoji_events_rounded,
      accentColor: AppColors.primaryNeon,
    ),
    HomeDestination(
      title: 'Membros',
      description:
          'Explore os jogadores cadastrados, confira medalhas de rank, funções preferidas e perfis competitivos.',
      ctaLabel: 'Ver Membros',
      route: '/members',
      icon: Icons.groups_rounded,
      accentColor: AppColors.dotaGold,
    ),
    HomeDestination(
      title: 'Cenário Pro',
      description:
          'Acompanhe partidas oficiais de Majors e campeonatos Tier A do Dota 2 com transmissões ao vivo.',
      ctaLabel: 'Acompanhar Partidas',
      route: '/pro-matches',
      icon: Icons.live_tv_rounded,
      accentColor: AppColors.primaryNeon,
      showLiveBadge: true,
    ),
  ];
}
