import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/invitations/presentation/invitations_admin_screen.dart';
import '../../features/admin/members/controllers/admin_members_controller.dart';
import '../../features/admin/members/presentation/admin_members_screen.dart';
import '../../features/admin/pending_results/presentation/admin_pending_results_screen.dart';
import '../../features/tournaments/models/tournament_dto.dart';
import '../../features/admin/tournaments/presentation/admin_tournaments_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_invite_screen.dart';
import '../../features/draft/presentation/draft_room_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/members/presentation/members_screen.dart';
import '../../features/player_stats/models/player_profile_summary_dto.dart';
import '../../features/player_stats/presentation/player_stats_screen.dart';
import '../../features/pro_matches/presentation/pro_matches_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/tsurus_live/presentation/tsurus_live_screen.dart';
import '../../features/tournaments/controllers/tournament_details_controller.dart';
import '../../features/tournaments/presentation/tournament_details_screen.dart';
import '../../features/tournaments/presentation/tournaments_screen.dart';
import '../network/auth_session_manager.dart';
import '../storage/token_storage.dart';
import 'app_mode.dart';

/// Gerenciador central de rotas e navegação da aplicação via [GoRouter].
class AppRouter {
  AppRouter._();

  @visibleForTesting
  static String resolveTournamentRedirect({
    required String tournamentId,
    String? rawTab,
    String? rawFrom,
  }) {
    final safeId = Uri.encodeComponent(tournamentId.trim());
    final safeTab = TournamentDetailTab.fromSlug(rawTab).slug;
    final queryString = rawFrom == 'admin' ? '?from=admin' : '';
    return '/tournaments/$safeId/$safeTab$queryString';
  }

  @visibleForTesting
  static String resolvePlayerMeRedirect({String? rawTab}) {
    if (rawTab == null || rawTab.trim().isEmpty) {
      return '/profile';
    }
    final safeTab = PlayerStatsTab.fromSlug(rawTab).slug;
    return '/profile?tab=$safeTab';
  }

  /// Chave global de navegação raiz, permitindo que o [AppFeedback]
  /// injete notificações no nível mais alto do Overlay da árvore de widgets.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

  /// Configuração de rotas da aplicação
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) async {
      final hasToken = await AuthSessionManager.instance.hasValidSession();
      final isLoggingIn = state.matchedLocation == '/login';
      final isPublicRoute = isLoggingIn ||
          state.matchedLocation.startsWith('/register');

      // 1. Bloqueia acesso a rotas privadas se o usuário não tiver token
      if (!hasToken && !isPublicRoute) {
        return '/login';
      }

      // 2. Se já autenticado e estiver no login, redireciona para a tela inicial adequada
      if (hasToken && isLoggingIn) {
        final profile = await TokenStorage.getUserProfile();
        if (profile != null && profile.canManageTournaments && profile.prefersAdminLanding) {
          AppModeState.setMode(AppMode.admin);
          return '/admin/invites';
        } else {
          AppModeState.setMode(AppMode.player);
          return '/';
        }
      }

      // 3. Proteção Estrita RBAC (Role-Based Access Control): Rotas /admin exclusivas para Administradores
      if (hasToken && state.matchedLocation.startsWith('/admin')) {
        final profile = await TokenStorage.getUserProfile();
        if (profile == null || !profile.canManageTournaments) {
          // Jogador comum tentando acessar painel de admin -> redireciona para a raiz
          AppModeState.setMode(AppMode.player);
          return '/';
        }
        AppModeState.setMode(AppMode.admin);
      } else if (hasToken && !isPublicRoute) {
        final isFromAdmin = state.uri.queryParameters['from'] == 'admin';
        if (isFromAdmin) {
          final profile = await TokenStorage.getUserProfile();
          if (profile != null && profile.canManageTournaments) {
            AppModeState.setMode(AppMode.admin);
          } else {
            AppModeState.setMode(AppMode.player);
          }
        } else {
          // Sincroniza automaticamente a Sidebar para o Modo Jogador ao navegar para /tournaments, /members ou /
          AppModeState.setMode(AppMode.player);
        }
      }

      return null;
    },
    routes: [
      // 1. Rota de Autenticação (Fora do Shell) - Tela Principal inicial
      GoRoute(
        path: '/login',
        name: 'login',
        pageBuilder: (context, state) => _buildSubtleFadePage(
          key: state.pageKey,
          child: LoginScreen(
            onLoginSuccess: () async {
              final profile = await TokenStorage.getUserProfile();
              if (profile != null && profile.canManageTournaments && profile.prefersAdminLanding) {
                AppModeState.setMode(AppMode.admin);
                if (context.mounted) context.go('/admin/invites');
              } else {
                AppModeState.setMode(AppMode.player);
                if (context.mounted) context.go('/');
              }
            },
          ),
        ),
      ),

      // 1.1 Rota Pública de Cadastro por Convite (Fora do Shell)
      GoRoute(
        path: '/register',
        name: 'register',
        pageBuilder: (context, state) {
          final code = state.uri.queryParameters['code'] ?? '';
          return _buildSubtleFadePage(
            key: state.pageKey,
            child: RegisterInviteScreen(code: code),
          );
        },
      ),

      // 2. Rotas Autenticadas (Dentro do Shell com Sidebar, TopBar e Mobile Drawer)
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/tournaments',
            name: 'tournaments',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const TournamentsScreen(),
            ),
          ),
          GoRoute(
            path: '/pro-matches',
            name: 'pro_matches',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const ProMatchesScreen(),
            ),
          ),
          GoRoute(
            path: '/live',
            name: 'tsurus_live',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const TsurusLiveScreen(),
            ),
          ),
          GoRoute(
            path: '/tournaments/:id',
            name: 'tournament_details',
            redirect: (context, state) {
              return resolveTournamentRedirect(
                tournamentId: state.pathParameters['id'] ?? '',
                rawTab: state.uri.queryParameters['tab'],
                rawFrom: state.uri.queryParameters['from'],
              );
            },
          ),
          // 2.1 Sala de Draft Oficial (Acesso em tela cheia com prioridade sobre o seletor genérico de abas)
          GoRoute(
            path: '/tournaments/:id/draft-room',
            name: 'tournament_draft_room',
            pageBuilder: (context, state) {
              final tournamentId = state.pathParameters['id'] ?? '';
              final extraTournament = state.extra is TournamentDto
                  ? state.extra as TournamentDto
                  : null;
              return _buildSubtleFadePage(
                key: ValueKey('draft_room_$tournamentId'),
                child: DraftRoomScreen(
                  tournamentId: tournamentId,
                  initialTournament: extraTournament,
                ),
              );
            },
          ),
          GoRoute(
            path: '/tournaments/:id/:tab',
            name: 'tournament_details_tab',
            pageBuilder: (context, state) {
              final tournamentId = state.pathParameters['id'] ?? '';
              final tabSlug = state.pathParameters['tab'];
              final extraTournament = state.extra is TournamentDto
                  ? state.extra as TournamentDto
                  : null;
              return _buildSubtleFadePage(
                key: ValueKey('tournament_details_$tournamentId'),
                child: TournamentDetailsScreen(
                  tournamentId: tournamentId,
                  initialTournament: extraTournament,
                  initialTab: TournamentDetailTab.fromSlug(tabSlug),
                ),
              );
            },
          ),
          GoRoute(
            path: '/members',
            name: 'members',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const MembersScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) {
              final tab = PlayerStatsTab.fromSlug(
                state.uri.queryParameters['tab'],
              );
              return _buildSubtleFadePage(
                key: const ValueKey('player_stats_me'),
                child: PlayerStatsScreen(
                  playerNick: 'me',
                  initialTab: tab,
                ),
              );
            },
          ),
          GoRoute(
            path: '/players/me',
            redirect: (context, state) {
              return resolvePlayerMeRedirect(
                rawTab: state.uri.queryParameters['tab'],
              );
            },
          ),
          GoRoute(
            path: '/players/:nick',
            name: 'player_stats',
            pageBuilder: (context, state) {
              final playerNick = state.pathParameters['nick'] ?? '';
              final tab = PlayerStatsTab.fromSlug(
                state.uri.queryParameters['tab'],
              );
              return _buildSubtleFadePage(
                key: ValueKey('player_stats_$playerNick'),
                child: PlayerStatsScreen(
                  playerNick: playerNick,
                  initialTab: tab,
                ),
              );
            },
          ),
          GoRoute(
            path: '/teams',
            redirect: (context, state) => '/members',
          ),
          GoRoute(
            path: '/matches',
            redirect: (context, state) => '/tournaments',
          ),
          GoRoute(
            path: '/admin',
            redirect: (context, state) => '/admin/invites',
          ),
          GoRoute(
            path: '/admin/invites',
            name: 'admin_invites',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const InvitationsAdminScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/members',
            name: 'admin_members',
            pageBuilder: (context, state) {
              final tabParam = state.uri.queryParameters['tab'];
              final initialTab = (tabParam == 'requests' || tabParam == 'recovery')
                  ? AdminMembersTab.recoveryRequests
                  : AdminMembersTab.members;

              return _buildSubtleFadePage(
                key: const ValueKey('admin_members_page'),
                child: AdminMembersScreen(
                  initialTab: initialTab,
                ),
              );
            },
          ),
          GoRoute(
            path: '/admin/tournaments',
            name: 'admin_tournaments',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const AdminTournamentsScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/tournaments/pending-results',
            name: 'admin_tournaments_pending_results',
            pageBuilder: (context, state) => _buildSubtleFadePage(
              key: state.pageKey,
              child: const AdminPendingResultsScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/settings',
            redirect: (context, state) => '/admin/invites',
          ),
        ],
      ),
    ],
  );
}

final Animatable<double> _fadeInTween =
    CurveTween(curve: const Interval(0.35, 1.0, curve: Curves.easeOut));

final Animatable<double> _fadeOutTween = Tween<double>(begin: 1.0, end: 0.0)
    .chain(CurveTween(curve: const Interval(0.0, 0.35, curve: Curves.easeIn)));

/// Transição fade-through sequencial (a tela anterior sai antes de a nova entrar, sem efeito fantasma)
CustomTransitionPage<T> _buildSubtleFadePage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 160),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation.drive(_fadeInTween),
        child: FadeTransition(
          opacity: secondaryAnimation.drive(_fadeOutTween),
          child: child,
        ),
      );
    },
  );
}
