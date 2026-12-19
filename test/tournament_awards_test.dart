import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/theme/app_theme.dart';
import 'package:tournament_creator_front/features/tournaments/controllers/tournament_details_controller.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_awards_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_dto.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/tournament_awards_tab.dart';

void main() {
  test('ApiEndpoints.tournamentAwards e TournamentDetailTab.awards', () {
    expect(
      ApiEndpoints.tournamentAwards('abc-123'),
      endsWith('/tournaments/abc-123/awards'),
    );
    expect(
      TournamentDetailTab.fromSlug('awards'),
      TournamentDetailTab.awards,
    );
  });

  test('visibleTabsFor inclui Hall da Fama apenas quando Completed', () {
    final completed = TournamentDto.fromJson({
      'id': '11111111-1111-1111-1111-111111111111',
      'name': 'Copa Tsurus',
      'status': 'Completed',
    });
    final playoffs = TournamentDto.fromJson({
      'id': '22222222-2222-2222-2222-222222222222',
      'name': 'Copa Tsurus 2',
      'status': 'Playoffs',
    });

    final completedController = TournamentDetailsController(
      tournamentId: completed.id,
      initialTournament: completed,
    );
    final playoffsController = TournamentDetailsController(
      tournamentId: playoffs.id,
      initialTournament: playoffs,
    );
    addTearDown(completedController.dispose);
    addTearDown(playoffsController.dispose);

    expect(
      completedController.visibleTabsFor(canManage: false),
      contains(TournamentDetailTab.awards),
    );
    expect(
      playoffsController.visibleTabsFor(canManage: false),
      isNot(contains(TournamentDetailTab.awards)),
    );
  });

  testWidgets('TournamentAwardsTab renderiza Pódio e Melhores da Edição',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final awards = TournamentAwardsDto.fromJson({
      'tournamentId': '11111111-1111-1111-1111-111111111111',
      'tournamentName': 'Copa Tsurus',
      'status': 'Completed',
      'completedAtUtc': '2026-12-18T20:00:00Z',
      'podium': [
        {
          'placement': 'Champion',
          'rank': 1,
          'teamId': 'aaaa',
          'teamName': 'Team Alpha',
          'players': [
            {
              'playerId': 'p1',
              'name': 'Souza',
              'roleInTeam': 'Captain',
            },
          ],
        },
      ],
      'editionRecords': [
        {
          'awardCode': 'HighestHeroDamage',
          'category': 'Combat',
          'title': 'Maior Dano a Heróis',
          'description': 'Maior dano em partida válida.',
          'teamId': 'aaaa',
          'teamName': 'Team Alpha',
          'playerId': 'p1',
          'playerName': 'Souza',
          'value': 45200.0,
          'displayValue': '45.2k',
          'heroId': 1,
          'heroName': 'Anti-Mage',
          'matchSeriesId': 'm1',
          'gameNumber': 2,
          'awardedAtUtc': '2026-12-18T20:00:00Z',
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TournamentAwardsTab(
              awards: awards,
              isLoading: false,
              errorMessage: null,
              onRetry: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('PÓDIO'), findsOneWidget);
    expect(find.text('MELHORES DO CAMPEONATO'), findsOneWidget);
    expect(find.text('PÓDIO OFICIAL'), findsOneWidget);
    expect(find.text('Team Alpha'), findsOneWidget);
    expect(find.text('Souza'), findsOneWidget);
    expect(find.text('RESERVAS'), findsOneWidget);
    expect(find.text('Vaga Reserva #1 — Sem reserva'), findsOneWidget);
    expect(find.text('Vaga Reserva #2 — Sem reserva'), findsOneWidget);

    await tester.tap(find.text('MELHORES DO CAMPEONATO'));
    await tester.pumpAndSettle();

    expect(find.text('MAIOR DANO A HERÓIS'), findsOneWidget);
    expect(find.text('45.2K'), findsOneWidget);
    expect(find.text('Souza'), findsOneWidget);
    expect(find.text('• Team Alpha'), findsOneWidget);
    expect(find.text('Jogo #2'), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });
}
