import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/theme/theme.dart';
import 'package:tournament_creator_front/features/draft/models/draft_player_dto.dart';
import 'package:tournament_creator_front/features/draft/models/draft_team_dto.dart';
import 'package:tournament_creator_front/features/tournaments/controllers/tournament_details_controller.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_game_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_status.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_team_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/upload_replay_response_dto.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_card/series_game_row.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_details/game_detail_dialog.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_details/game_submit_result_dialog.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/tournament_matches_tab.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/tournament_series_card.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/tournament_teams_tab.dart';

TournamentDto _buildTournament({
  TournamentStatus status = TournamentStatus.groupStage,
  bool isResultSubmissionLocked = false,
}) {
  return TournamentDto(
    id: 'tour-1',
    name: 'Tsurus Cup',
    status: status,
    teamCount: 4,
    groupCount: 1,
    formatType: 'GroupStageAndPlayoffs',
    playoffFormat: 'SingleElimination',
    createdAtUtc: DateTime(2026, 12, 1),
    isResultSubmissionLocked: isResultSubmissionLocked,
    teams: const [
      TournamentTeamDto(id: 'team-a', name: 'Time Alpha'),
      TournamentTeamDto(id: 'team-b', name: 'Time Beta'),
      TournamentTeamDto(id: 'team-c', name: 'Time Gamma'),
      TournamentTeamDto(id: 'team-d', name: 'Time Delta'),
    ],
  );
}

List<DraftTeamDto> _buildDraftTeams() {
  return const [
    DraftTeamDto(
      id: 'team-a',
      name: 'Time Alpha',
      captainId: 'cap-a',
      pickOrder: 0,
    ),
    DraftTeamDto(
      id: 'team-b',
      name: 'Time Beta',
      captainId: 'cap-b',
      pickOrder: 1,
    ),
    DraftTeamDto(
      id: 'team-c',
      name: 'Time Gamma',
      captainId: 'cap-c',
      pickOrder: 2,
    ),
    DraftTeamDto(
      id: 'team-d',
      name: 'Time Delta',
      captainId: 'cap-d',
      pickOrder: 3,
    ),
  ];
}

MatchSeriesSummaryDto _buildSeries({
  String id = 'series-1',
  String slotCode = 'G_R1_M1',
  String status = 'InProgress',
  String? teamAId = 'team-a',
  String? teamBId = 'team-b',
  List<MatchGameSummaryDto> games = const [],
  bool hasPendingSubmission = false,
}) {
  return MatchSeriesSummaryDto(
    id: id,
    tournamentId: 'tour-1',
    slotCode: slotCode,
    format: 'Bo3',
    status: status,
    teamAId: teamAId,
    teamAName: teamAId != null ? 'Time Alpha' : null,
    teamBId: teamBId,
    teamBName: teamBId != null ? 'Time Beta' : null,
    scoreTeamA: games.where((g) => g.winnerTeamId == teamAId).length,
    scoreTeamB: games.where((g) => g.winnerTeamId == teamBId).length,
    games: games,
    hasPendingSubmission: hasPendingSubmission,
  );
}

const MatchGameSummaryDto _playedGame1 = MatchGameSummaryDto(
  id: 'game-1',
  gameNumber: 1,
  resultSource: 'ReplayParser',
  winnerTeamId: 'team-a',
  durationSeconds: 36 * 60 + 10,
  teamAKills: 24,
  teamBKills: 14,
);

void main() {
  group('SYNC-20261208-01 — Elegibilidade do Capitão & Contrato de Replay', () {
    test('permite apenas capitães de TeamA ou TeamB em série ativa e bloqueia admin/não-capitão', () {
      final tournament = _buildTournament(status: TournamentStatus.groupStage);
      final draftTeams = _buildDraftTeams();
      final series = _buildSeries();

      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournament,
          match: series,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isTrue,
      );

      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournament,
          match: series,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-b',
          isGlobalResultSubmissionLocked: false,
        ),
        isTrue,
      );

      // Capitão de outro time não pode enviar nesta série
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournament,
          match: series,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-c',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );

      // Jogador comum / terceiro não é capitão
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournament,
          match: series,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'regular-player',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );

      // Admin segue o fluxo de Admin, não o fluxo restrito de Capitão
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournament,
          match: series,
          draftTeams: draftTeams,
          canManage: true,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );
    });

    test('bloqueia por status do torneio, trava, série concluída, times indefinidos e grupos nos playoffs', () {
      final draftTeams = _buildDraftTeams();
      final groupSeries = _buildSeries(slotCode: 'G_R1_M1');
      final playoffSeries = _buildSeries(slotCode: 'UPPER_R1_M1');

      for (final blockedStatus in [
        TournamentStatus.completed,
        TournamentStatus.canceled,
        TournamentStatus.registrationOpen,
      ]) {
        expect(
          TournamentDetailsController.isCaptainEligibleForReplay(
            tournament: _buildTournament(status: blockedStatus),
            match: groupSeries,
            draftTeams: draftTeams,
            canManage: false,
            currentUserId: 'cap-a',
            isGlobalResultSubmissionLocked: false,
          ),
          isFalse,
        );
      }

      // Trava do torneio ou trava global
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: _buildTournament(isResultSubmissionLocked: true),
          match: groupSeries,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: _buildTournament(),
          match: groupSeries,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: true,
        ),
        isFalse,
      );

      // Série concluída ou sem teamA/teamB
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: _buildTournament(),
          match: _buildSeries(status: 'Completed'),
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: _buildTournament(),
          match: _buildSeries(teamBId: null),
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );

      // Em Playoffs: bloqueia Fase de Grupos e libera série de Playoffs
      final playoffsTournament = _buildTournament(status: TournamentStatus.playoffs);
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: playoffsTournament,
          match: groupSeries,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );
      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: playoffsTournament,
          match: playoffSeries,
          draftTeams: draftTeams,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isTrue,
      );
    });

    test('endpoint de upload de replay não envia requestUserId na query string', () {
      final url = ApiEndpoints.matchReplay('match-123');
      expect(url, endsWith('/matches/match-123/replay'));
      expect(url.contains('requestUserId'), isFalse);
    });
  });

  group('SYNC-20261208-01 — Widgets do Fluxo de Capitão vs Não-Capitão vs Admin', () {
    testWidgets('GameSubmitResultDialog(replayOnly: true) exibe apenas Replay (.dem) sem abas Manual/W.O./Reverter',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      GameSubmitResultPayload? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await GameSubmitResultDialog.show(
                    context,
                    series: _buildSeries(games: const [_playedGame1]),
                    gameNumber: 2,
                    replayOnly: true,
                  );
                },
                child: const Text('OPEN_CAPTAIN_DIALOG'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_CAPTAIN_DIALOG'));
      await tester.pumpAndSettle();

      expect(find.text('GAME #2 • ENVIAR REPLAY'), findsOneWidget);
      expect(find.text('REPLAY (.DEM)'), findsNothing);
      expect(find.text('MANUAL / W.O.'), findsNothing);
      expect(find.text('REVERTER'), findsNothing);
      expect(find.text('SELECIONAR ARQUIVO .DEM'), findsOneWidget);

      await tester.tap(find.text('SELECIONAR ARQUIVO .DEM'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.mode, GameSubmitResultMode.replay);
    });

    testWidgets(
      'TournamentSeriesCard para Capitão libera apenas o próximo mapa pendente e mantém mapa concluído somente leitura',
      (tester) async {
        final series = _buildSeries(games: const [_playedGame1]);
        int? uploadedGameIndex;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: series,
                  isMobile: false,
                  isAdmin: false,
                  canCaptainUploadReplay: true,
                  onCaptainUploadReplay: (_, gIdx) => uploadedGameIndex = gIdx,
                ),
              ),
            ),
          ),
        );

        // G1 já jogado: sem modo admin e sem edição
        final row = tester.widget<SeriesGameRow>(find.byType(SeriesGameRow));
        expect(row.isAdmin, isFalse);
        expect(row.onEditResult, isNull);

        // Hover em G1 não exibe overlay de edição
        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.text('G1')));
        await tester.pumpAndSettle();
        expect(find.text('EDITAR RESULTADO'), findsNothing);

        // G2 (próximo mapa pendente = games.length + 1) mostra ação de replay
        expect(find.text('ENVIAR REPLAY (.DEM)'), findsOneWidget);
        // G3 permanece bloqueado como partida ainda não iniciada
        expect(find.text('PARTIDA AINDA NÃO INICIADA'), findsOneWidget);

        await tester.tap(find.text('PARTIDA AINDA NÃO INICIADA'));
        await tester.pump();
        expect(uploadedGameIndex, isNull);

        await tester.tap(find.text('ENVIAR REPLAY (.DEM)'));
        await tester.pump();
        expect(uploadedGameIndex, 2);

        // Clicar no G1 concluído abre apenas GameDetailDialog
        await tester.tap(find.text('G1'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(GameDetailDialog), findsOneWidget);
      },
    );

    testWidgets(
      'TournamentSeriesCard para Não-Capitão oculta envio de replay e mantém tudo somente visualização',
      (tester) async {
        final series = _buildSeries(games: const [_playedGame1]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: series,
                  isMobile: false,
                  isAdmin: false,
                  canCaptainUploadReplay: false,
                ),
              ),
            ),
          ),
        );

        expect(find.text('ENVIAR REPLAY (.DEM)'), findsNothing);
        expect(find.text('PARTIDA AINDA NÃO INICIADA'), findsNWidgets(2));
        final row = tester.widget<SeriesGameRow>(find.byType(SeriesGameRow));
        expect(row.isAdmin, isFalse);
        expect(row.onEditResult, isNull);
      },
    );

    testWidgets(
      'TournamentSeriesCard para Admin mantém ações completas de enviar e editar resultado',
      (tester) async {
        final series = _buildSeries(games: const [_playedGame1]);
        int? recordedGameIndex;
        int? editedGameIndex;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: series,
                  isMobile: false,
                  isAdmin: true,
                  onRecordResult: (_, gIdx) => recordedGameIndex = gIdx,
                  onEditResult: (_, gIdx) => editedGameIndex = gIdx,
                ),
              ),
            ),
          ),
        );

        expect(find.text('ENVIAR REPLAY (.DEM)'), findsNothing);

        final row = tester.widget<SeriesGameRow>(find.byType(SeriesGameRow));
        expect(row.isAdmin, isTrue);
        expect(row.onEditResult, isNotNull);

        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.text('G1')));
        await tester.pumpAndSettle();

        expect(find.text('EDITAR RESULTADO'), findsOneWidget);
        await tester.tap(find.text('EDITAR RESULTADO'));
        await tester.pump();
        expect(editedGameIndex, 1);

        await tester.tap(find.text('PARTIDA AINDA NÃO INICIADA').first);
        await tester.pump();
        expect(recordedGameIndex, 2);
      },
    );

    testWidgets(
      'TournamentMatchesTab libera envio de replay apenas na série do capitão durante GroupStage e bloqueia grupos em Playoffs',
      (tester) async {
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final matches = [
          _buildSeries(
            id: 'm-cap',
            slotCode: 'G_R1_M1',
            teamAId: 'team-a',
            teamBId: 'team-b',
          ),
          _buildSeries(
            id: 'm-other',
            slotCode: 'G_R1_M2',
            teamAId: 'team-c',
            teamBId: 'team-d',
          ),
        ];

        // Durante GroupStage: apenas 1 card (m-cap) recebe ação no G1
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentMatchesTab(
                  tournament: _buildTournament(status: TournamentStatus.groupStage),
                  matches: matches,
                  draftTeams: _buildDraftTeams(),
                  isAdmin: false,
                  currentUserId: 'cap-a',
                  onCaptainUploadReplay: (_, __) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ENVIAR REPLAY (.DEM)'), findsOneWidget);

        // Durante Playoffs: partidas de grupos não podem receber replay de capitão
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentMatchesTab(
                  tournament: _buildTournament(status: TournamentStatus.playoffs),
                  matches: matches,
                  draftTeams: _buildDraftTeams(),
                  isAdmin: false,
                  currentUserId: 'cap-a',
                  onCaptainUploadReplay: (_, __) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ENVIAR REPLAY (.DEM)'), findsNothing);
      },
    );
  });

  group('SYNC-20261208-02 — Indicador hasPendingSubmission e UploadReplayResponseDto', () {
    test('parsing de hasPendingSubmission e UploadReplayResponseDto', () {
      final summary = MatchSeriesSummaryDto.fromJson({
        'id': 's-1',
        'tournamentId': 't-1',
        'slotCode': 'G_R1_M1',
        'format': 'Bo3',
        'status': 'InProgress',
        'hasPendingSubmission': true,
      });
      expect(summary.hasPendingSubmission, isTrue);

      final detail = MatchSeriesDto.fromJson({
        'id': 's-1',
        'tournamentId': 't-1',
        'slotCode': 'G_R1_M1',
        'format': 'Bo3',
        'status': 'InProgress',
        'hasPendingSubmission': true,
      });
      expect(detail.hasPendingSubmission, isTrue);

      final uploadPending = UploadReplayResponseDto.fromJson({
        'dotaMatchId': 99887766,
        'winnerTeamId': 'team-a',
        'winnerTeamName': 'Time Alpha',
        'gameNumber': 1,
        'durationSeconds': 2100,
        'scoreTeamA': 0,
        'scoreTeamB': 0,
        'status': 'PendingApproval',
        'message': 'Replay validado e enviado para aprovação da administração.',
        'isPendingApproval': true,
        'pendingSubmissionId': 'sub-123',
      });
      expect(uploadPending.isPendingApproval, isTrue);
      expect(uploadPending.pendingSubmissionId, 'sub-123');
      expect(uploadPending.dotaMatchId, 99887766);
    });

    testWidgets(
      'TournamentSeriesCard com hasPendingSubmission=true bloqueia envio do Capitão e exibe Aguardando Aprovação do Admin',
      (tester) async {
        final series = _buildSeries(hasPendingSubmission: true);
        int? captainTapIndex;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentSeriesCard(
                  match: series,
                  isMobile: false,
                  isAdmin: false,
                  canCaptainUploadReplay: true,
                  onCaptainUploadReplay: (_, idx) => captainTapIndex = idx,
                ),
              ),
            ),
          ),
        );

        expect(find.text('AGUARDANDO APROVAÇÃO DO ADMIN'), findsOneWidget);
        expect(find.text('ENVIAR REPLAY (.DEM)'), findsNothing);

        await tester.tap(find.text('AGUARDANDO APROVAÇÃO DO ADMIN'));
        await tester.pump();
        expect(captainTapIndex, isNull);
      },
    );
  });

  group('SYNC-20261208-03 — TournamentTeamDto com CaptainId, Starters e Reserves (sem draftSnapshot)', () {
    test('TournamentTeamDto.fromJson parseia captainId, starters e reserves e libera capitão sem draftTeams', () {
      final teamA = TournamentTeamDto.fromJson({
        'id': 'team-a',
        'name': 'Time Alpha',
        'captainId': 'cap-a',
        'starters': [
          {'id': 'cap-a', 'name': 'CapAlpha'},
          {'id': 'p-2', 'name': 'Player2'},
        ],
        'reserves': [
          {'id': 'r-1', 'name': 'Sub1'},
        ],
      });
      expect(teamA.captainId, 'cap-a');
      expect(teamA.starters.length, 2);
      expect(teamA.reserves.length, 1);
      expect(teamA.hasRoster, isTrue);

      final tournamentWithRoster = TournamentDto(
        id: 'tour-1',
        name: 'Tsurus Cup',
        status: TournamentStatus.groupStage,
        teamCount: 2,
        groupCount: 1,
        formatType: 'GroupStageAndPlayoffs',
        playoffFormat: 'SingleElimination',
        createdAtUtc: DateTime(2026, 12, 1),
        teams: [
          teamA,
          const TournamentTeamDto(
            id: 'team-b',
            name: 'Time Beta',
            captainId: 'cap-b',
          ),
        ],
      );

      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournamentWithRoster,
          match: _buildSeries(),
          draftTeams: null,
          canManage: false,
          currentUserId: 'cap-a',
          isGlobalResultSubmissionLocked: false,
        ),
        isTrue,
      );

      expect(
        TournamentDetailsController.isCaptainEligibleForReplay(
          tournament: tournamentWithRoster,
          match: _buildSeries(),
          draftTeams: null,
          canManage: false,
          currentUserId: 'regular-player',
          isGlobalResultSubmissionLocked: false,
        ),
        isFalse,
      );
    });

    testWidgets(
      'TournamentTeamsTab exibe capitão, titulares e reservas via tournament.teams mesmo com draftSnapshot null',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final tournament = TournamentDto(
          id: 'tour-1',
          name: 'Tsurus Cup',
          status: TournamentStatus.groupStage,
          teamCount: 1,
          groupCount: 1,
          formatType: 'GroupStageAndPlayoffs',
          playoffFormat: 'SingleElimination',
          createdAtUtc: DateTime(2026, 12, 1),
          teams: const [
            TournamentTeamDto(
              id: 'team-a',
              name: 'Time Alpha',
              captainId: 'cap-a',
              starters: [
                DraftPlayerDto(id: 'cap-a', name: 'CapAlpha'),
                DraftPlayerDto(id: 'p-2', name: 'PlayerTwo'),
              ],
              reserves: [
                DraftPlayerDto(id: 'r-1', name: 'SubOne'),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TournamentTeamsTab(
                  tournament: tournament,
                  draftSnapshot: null,
                  canManage: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CapAlpha'), findsOneWidget);
        expect(find.text('PlayerTwo'), findsOneWidget);
        expect(find.text('SubOne'), findsOneWidget);
        expect(find.text('Capitão não definido'), findsNothing);
      },
    );
  });
}
