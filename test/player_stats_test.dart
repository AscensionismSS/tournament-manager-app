import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/shared_widgets/app_card.dart';
import 'package:tournament_creator_front/core/shared_widgets/app_player_card.dart';
import 'package:tournament_creator_front/core/theme/app_theme.dart';
import 'package:tournament_creator_front/features/player_stats/models/player_matches_dto.dart';
import 'package:tournament_creator_front/features/player_stats/models/player_stats_dto.dart';
import 'package:tournament_creator_front/features/player_stats/models/player_titles_dto.dart';
import 'package:tournament_creator_front/features/player_stats/presentation/widgets/player_overview_tab.dart';
import 'package:tournament_creator_front/features/player_stats/presentation/widgets/player_titles_tab.dart';

void main() {
  testWidgets('AppPlayerCard dispara onTap ao clicar', (tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SizedBox(
            width: 460,
            height: 152,
            child: AppPlayerCard(
              nickname: 'eu.souza',
              rankDetail: 'Ancient 3',
              rankStars: 3,
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('eu.souza'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('PlayerOverviewTab, PlayerTitlesTab e PlayerMatchesTab renderizam sem erros',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final stats = PlayerStatsDto.fromJson({
      'profile': {
        'displayName': 'Souza',
        'personaName': 'eu.souza',
        'rankTier': 63,
        'roles': ['safe_lane', 'mid_lane'],
        'preferredRole': 'safe_lane',
      },
      'summary': {
        'totalGames': 10,
        'wins': 7,
        'losses': 3,
        'winRate': 70.0,
        'avgKda': 5.81,
        'tournamentsPlayed': 2,
        'titlesWon': 1,
      },
      'heroPool': [
        {
          'heroId': 1,
          'games': 4,
          'wins': 3,
          'losses': 1,
          'winRate': 75.0,
          'avgKda': 6.0,
        },
      ],
      'personalRecords': {
        'mostKills': {
          'value': 18,
          'heroId': 1,
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'matchSeriesId': '22222222-2222-2222-2222-222222222222',
          'gameNumber': 1,
          'durationSeconds': 2400,
        },
      },
      'availableTournaments': [
        {
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
        },
      ],
    });

    final titles = PlayerTitlesDto.fromJson({
      'totalTitles': 1,
      'runnerUpCount': 0,
      'top3Count': 1,
      'titles': [
        {
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'teamId': '44444444-4444-4444-4444-444444444444',
          'teamName': 'Team Alpha',
          'roleInTeam': 'Capitão',
          'awardedAtUtc': '2026-10-01T00:00:00Z',
        },
      ],
      'editionAwards': [
        {
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'teamId': '44444444-4444-4444-4444-444444444444',
          'teamName': 'Team Alpha',
          'awardCode': 'HighestGpm',
          'category': 'Economy',
          'title': 'Maior GPM da Edição',
          'description': 'Maior GPM em uma partida válida.',
          'value': 842.0,
          'displayValue': '842 GPM',
          'heroId': 1,
          'heroName': 'Anti-Mage',
          'matchSeriesId': '22222222-2222-2222-2222-222222222222',
          'gameNumber': 1,
          'awardedAtUtc': '2026-10-01T00:00:00Z',
        },
      ],
      'tournamentsHistory': [
        {
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'status': 'Completed',
          'teamId': '44444444-4444-4444-4444-444444444444',
          'teamName': 'Team Alpha',
          'roleInTeam': 'Capitão',
          'placement': 'Champion',
          'gamesPlayed': 5,
          'wins': 4,
          'losses': 1,
          'avgKda': 5.2,
          'createdAtUtc': '2026-09-20T00:00:00Z',
        },
      ],
    });

    final matches = PlayerMatchesPageDto.fromJson({
      'page': 1,
      'pageSize': 15,
      'totalCount': 2,
      'totalPages': 1,
      'items': [
        {
          'matchSeriesId': '22222222-2222-2222-2222-222222222222',
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'gameNumber': 1,
          'teamId': '44444444-4444-4444-4444-444444444444',
          'teamName': 'Team Alpha',
          'isWin': true,
          'resultSource': 'ReplayParser',
          'isWalkover': false,
          'durationSeconds': 2100,
          'heroId': 1,
          'kills': 10,
          'deaths': 2,
          'assists': 8,
        },
        {
          'matchSeriesId': '55555555-5555-5555-5555-555555555555',
          'tournamentId': '33333333-3333-3333-3333-333333333333',
          'tournamentName': 'Copa Tsurus',
          'gameNumber': 1,
          'teamId': '44444444-4444-4444-4444-444444444444',
          'teamName': 'Team Alpha',
          'opponentTeamName': 'Team Gamma',
          'scoreTeamA': 1,
          'scoreTeamB': 0,
          'isWin': true,
          'resultSource': 'Manual',
          'isWalkover': true,
          'durationSeconds': 0,
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                PlayerOverviewTab(
                  stats: stats,
                  matchesPage: matches,
                  selectedTournamentId: null,
                  selectedHeroId: null,
                  selectedResult: 'all',
                  includeWalkovers: false,
                  includeManual: false,
                  isLoadingMatches: false,
                  matchesError: null,
                  onTournamentChanged: (_) {},
                  onHeroChanged: (_) {},
                  onResultChanged: (_) {},
                  onIncludeWalkoversChanged: (_) {},
                  onIncludeManualChanged: (_) {},
                  onClearFilters: () {},
                  onPageChanged: (_) {},
                  onOpenMatch: (_) {},
                  onRetryMatches: () {},
                ),
                PlayerTitlesTab(
                  titlesData: titles,
                  isLoading: false,
                  errorMessage: null,
                  onRetry: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('TOP 3 HERÓIS MAIS JOGADOS'), findsOneWidget);
    expect(find.text('RECORDES PESSOAIS'), findsOneWidget);
    expect(find.text('TROFÉUS CONQUISTADOS'), findsOneWidget);
    expect(find.text('PRÊMIOS DA EDIÇÃO'), findsOneWidget);
    expect(find.text('Maior GPM da Edição'), findsOneWidget);
    expect(find.text('842 GPM'), findsOneWidget);
    expect(find.text('W.O.'), findsOneWidget);

    final leftBottom = tester.getRect(find.byType(AppCard).at(0)).bottom;
    final rightBottom = tester.getRect(find.byType(AppCard).at(2)).bottom;
    expect(
      (leftBottom - rightBottom).abs(),
      lessThanOrEqualTo(1.0),
      reason: 'leftBottom=$leftBottom vs rightBottom=$rightBottom',
    );
  });
}
