import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_game_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_game_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_card/series_game_row.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_details/game_detail_dialog.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/tournament_series_card.dart';

void main() {
  group('TournamentSeriesCard Widget Tests', () {
    testWidgets('renders teams, score pill, G1 placeholder slots and direct game row actions',
        (tester) async {
      const match = MatchSeriesSummaryDto(
        id: 'series-1',
        tournamentId: 't-1',
        slotCode: 'G_R1_M1',
        format: 'Bo3',
        status: 'Pending',
        teamAId: 'team-a',
        teamAName: 'Gaming Legion',
        scoreTeamA: 0,
        teamBId: 'team-b',
        teamBName: 'Alpha Wolves',
        scoreTeamB: 0,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TournamentSeriesCard(
              match: match,
              isMobile: false,
            ),
          ),
        ),
      );

      // Verify teams are rendered
      expect(find.text('GAMING LEGION'), findsOneWidget);
      expect(find.text('ALPHA WOLVES'), findsOneWidget);

      // Verify series score pill
      expect(find.text('0  -  0'), findsOneWidget);

      // Verify game row identifiers for Bo3 (G1, G2, G3)
      expect(find.text('G1'), findsOneWidget);
      expect(find.text('G2'), findsOneWidget);
      expect(find.text('G3'), findsOneWidget);

      // Verify unplayed games show clean pending status text without placeholder clutter
      expect(find.text('PARTIDA AINDA NÃO INICIADA'), findsNWidgets(3));

      // Verify status label is A DEFINIR when unplayed
      expect(find.text('A DEFINIR'), findsOneWidget);
    });

    testWidgets('tapping game row opens GameDetailDialog with map navigation when played',
        (tester) async {
      const match = MatchSeriesSummaryDto(
        id: 'series-dialog-test',
        tournamentId: 't-1',
        slotCode: 'G_R1_M1',
        format: 'Bo3',
        status: 'Ongoing',
        teamAId: 'team-a',
        teamAName: 'Team Radiance',
        scoreTeamA: 1,
        teamBId: 'team-b',
        teamBName: 'Team Dire',
        scoreTeamB: 0,
        games: [
          MatchGameSummaryDto(
            id: 'g-1',
            gameNumber: 1,
            resultSource: 'ReplayParser',
            winnerTeamId: 'team-a',
            durationSeconds: 1800,
            teamAKills: 20,
            teamBKills: 15,
          ),
          MatchGameSummaryDto(
            id: 'g-2',
            gameNumber: 2,
            resultSource: 'ReplayParser',
            winnerTeamId: 'team-b',
            durationSeconds: 2100,
            teamAKills: 18,
            teamBKills: 25,
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TournamentSeriesCard(
              match: match,
              isMobile: false,
            ),
          ),
        ),
      );

      // Tap the second game row (G2)
      await tester.tap(find.text('G2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Verify GameDetailDialog opened in on-demand loading state
      expect(find.byType(GameDetailDialog), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Verify map navigation when GameDetailDialog receives full MatchSeriesDto
      const fullMatch = MatchSeriesDto(
        id: 'series-dialog-test',
        tournamentId: 't-1',
        slotCode: 'G_R1_M1',
        format: 'Bo3',
        status: 'Ongoing',
        teamAId: 'team-a',
        teamAName: 'Team Radiance',
        scoreTeamA: 1,
        teamBId: 'team-b',
        teamBName: 'Team Dire',
        scoreTeamB: 0,
        games: [
          MatchGameDto(
            id: 'g-1',
            gameNumber: 1,
            resultSource: 'ReplayParser',
            winnerTeamId: 'team-a',
            durationSeconds: 1800,
            teamAKills: 20,
            teamBKills: 15,
          ),
          MatchGameDto(
            id: 'g-2',
            gameNumber: 2,
            resultSource: 'ReplayParser',
            winnerTeamId: 'team-b',
            durationSeconds: 2100,
            teamAKills: 18,
            teamBKills: 25,
          ),
        ],
      );

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => GameDetailDialog.show(
                  context,
                  series: fullMatch,
                  initialGameNumber: 2,
                ),
                child: const Text('OPEN_DIALOG'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_DIALOG'));
      await tester.pumpAndSettle();

      expect(find.text('Jogo 2'), findsOneWidget);

      // Tap select box to open dropdown and choose Jogo 1
      await tester.tap(find.text('Jogo 2'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jogo 1').last);
      await tester.pumpAndSettle();

      // Verify navigated to Map 1
      expect(find.text('Jogo 1'), findsOneWidget);
    });

    testWidgets('renders played game with hero stats and win indicators',
        (tester) async {
      const playedMatch = MatchSeriesSummaryDto(
        id: 'series-2',
        tournamentId: 't-1',
        slotCode: 'G_R1_M2',
        format: 'Bo1',
        status: 'Completed',
        teamAId: 'team-a',
        teamAName: 'Team Radiance',
        scoreTeamA: 1,
        teamBId: 'team-b',
        teamBName: 'Team Dire',
        scoreTeamB: 0,
        winnerTeamId: 'team-a',
        games: [
          MatchGameSummaryDto(
            id: 'g-1',
            gameNumber: 1,
            resultSource: 'ReplayParser',
            winnerTeamId: 'team-a',
            durationSeconds: 2543, // 42:23
            teamAKills: 27,
            teamBKills: 21,
            firstPickTeamId: 'team-a',
            teamAHeroIds: [1, 2],
            teamBHeroIds: [3],
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TournamentSeriesCard(
              match: playedMatch,
              isMobile: false,
            ),
          ),
        ),
      );

      // Verify game score in row
      expect(find.text('27'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      // Verify duration
      expect(find.text('42:23'), findsOneWidget);
      // Verify SeriesGameRow is rendered
      expect(find.byType(SeriesGameRow), findsOneWidget);
      // Verify FP is rendered for Team A
      expect(
          find.byTooltip('First Pick (Primeira Escolha no Draft)'), findsOneWidget);
      // Verify status label is FINALIZADO
      expect(find.text('FINALIZADO'), findsOneWidget);
    });

    testWidgets('renders format and status badges cleanly in top strip without gear icon',
        (tester) async {
      const match = MatchSeriesSummaryDto(
        id: 'series-admin',
        tournamentId: 't-1',
        slotCode: 'G_R1_M1',
        format: 'Bo3',
        status: 'Ongoing',
        teamAId: 'team-a',
        teamAName: 'Team A',
        teamBId: 'team-b',
        teamBName: 'BetBoom Team',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TournamentSeriesCard(
              match: match,
              isMobile: false,
              isAdmin: true,
            ),
          ),
        ),
      );

      // Verify gear icon is not present
      expect(find.byIcon(Icons.settings_outlined), findsNothing);
      // Verify format and status badges are present
      expect(find.text('MD3'), findsOneWidget);
      expect(find.text('EM ANDAMENTO'), findsOneWidget);
    });

    testWidgets(
      'renders standardized RESULTADO MANUAL and W.O. rows with W winner indicator',
      (tester) async {
        const match = MatchSeriesSummaryDto(
          id: 'series-std',
          tournamentId: 't-1',
          slotCode: 'SF_R1_M1',
          format: 'Bo3',
          status: 'InProgress',
          teamAId: 'team-a',
          teamAName: 'Time 1',
          teamBId: 'team-b',
          teamBName: 'Time 4',
          scoreTeamA: 1,
          scoreTeamB: 1,
          games: [
            MatchGameSummaryDto(
              id: 'g1',
              gameNumber: 1,
              resultSource: 'Manual',
              winnerTeamId: 'team-a',
              durationSeconds: 35 * 60,
              teamAKills: 20,
              teamBKills: 12,
            ),
            MatchGameSummaryDto(
              id: 'g2',
              gameNumber: 2,
              resultSource: 'Walkover',
              winnerTeamId: 'team-b',
              isWalkover: true,
            ),
          ],
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: match,
                  isMobile: false,
                ),
              ),
            ),
          ),
        );

        expect(find.text('RESULTADO MANUAL'), findsNWidgets(2));
        expect(find.text('W.O.'), findsNWidgets(3)); // 2 lados + centro
        expect(find.text('W'), findsNWidgets(2)); // 1 por jogo vencedor
        expect(find.text('SEM DETALHES DE DRAFT'), findsNothing);
        expect(find.text('VENCEDOR POR W.O.'), findsNothing);
        expect(find.text('DERROTA POR W.O.'), findsNothing);
      },
    );

    testWidgets(
      'renders 3-digit kills and H:MM:SS duration on a single line without wrapping',
      (tester) async {
        const match = MatchSeriesSummaryDto(
          id: 'series-3digits',
          tournamentId: 't-1',
          slotCode: 'SF_R1_M1',
          format: 'Bo3',
          status: 'InProgress',
          teamAId: 'team-a',
          teamAName: 'Time 1',
          teamBId: 'team-b',
          teamBName: 'Time 4',
          scoreTeamA: 0,
          scoreTeamB: 1,
          games: [
            MatchGameSummaryDto(
              id: 'g1',
              gameNumber: 1,
              resultSource: 'Manual',
              winnerTeamId: 'team-b',
              durationSeconds: 3600 + 45 * 60 + 30,
              teamAKills: 125,
              teamBKills: 999,
            ),
          ],
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: match,
                  isMobile: false,
                ),
              ),
            ),
          ),
        );

        expect(find.text('1:45:30'), findsOneWidget);
        expect(find.text('125'), findsOneWidget);
        expect(find.text('999'), findsOneWidget);
      },
    );
  });
}
