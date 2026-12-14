import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/navigation/app_mode.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/storage/token_storage.dart';
import 'package:tournament_creator_front/core/theme/theme.dart';
import 'package:tournament_creator_front/features/admin/pending_results/controllers/admin_pending_results_controller.dart';
import 'package:tournament_creator_front/features/admin/pending_results/models/pending_replay_submission_dto.dart';
import 'package:tournament_creator_front/features/admin/pending_results/presentation/widgets/pending_result_mobile_card.dart';
import 'package:tournament_creator_front/features/admin/pending_results/presentation/widgets/pending_results_table.dart';
import 'package:tournament_creator_front/features/auth/models/login_response.dart';
import 'package:tournament_creator_front/features/shell/presentation/desktop_sidebar.dart';

PendingReplaySubmissionDto _buildSubmission({
  String id = 'sub-1',
  String status = 'Pending',
  String? rejectionReason,
}) {
  return PendingReplaySubmissionDto.fromJson({
    'id': id,
    'tournamentId': 'tour-1',
    'tournamentName': 'Tsurus Cup #5',
    'matchSeriesId': 'match-1',
    'slotCode': 'G_R1_M1',
    'teamAName': 'Time Alpha',
    'teamBName': 'Time Beta',
    'gameNumber': 1,
    'dotaMatchId': 8123456789,
    'winnerTeamId': 'team-a',
    'winnerTeamName': 'Time Alpha',
    'durationSeconds': 2415,
    'teamAKills': 32,
    'teamBKills': 18,
    'submittedByUserId': 'cap-1',
    'submittedAtUtc': '2026-12-08T03:00:00Z',
    'status': status,
    'reviewedByUserId': status == 'Pending' ? null : 'admin-1',
    'reviewedAtUtc': status == 'Pending' ? null : '2026-12-08T03:15:00Z',
    'rejectionReason': rejectionReason,
  });
}

void main() {
  group('SYNC-20261208-02 — Endpoints e DTO de Pendências de Resultado', () {
    test('ApiEndpoints monta corretamente URLs de pending-submissions', () {
      expect(
        ApiEndpoints.pendingReplaySubmissions(status: 'Pending'),
        endsWith('/matches/pending-submissions?status=Pending'),
      );
      expect(
        ApiEndpoints.pendingReplaySubmissions(
          tournamentId: 'tour-1',
          status: 'Approved',
        ),
        endsWith('/matches/pending-submissions?tournamentId=tour-1&status=Approved'),
      );
      expect(
        ApiEndpoints.approvePendingReplaySubmission('sub-1'),
        endsWith('/matches/pending-submissions/sub-1/approve'),
      );
      expect(
        ApiEndpoints.rejectPendingReplaySubmission('sub-1'),
        endsWith('/matches/pending-submissions/sub-1/reject'),
      );
    });

    test('PendingReplaySubmissionDto.fromJson e getters de apresentação', () {
      final pending = _buildSubmission(status: 'Pending');
      expect(pending.isPending, isTrue);
      expect(pending.isApproved, isFalse);
      expect(pending.isRejected, isFalse);
      expect(pending.statusLabel, 'PENDENTE');
      expect(pending.matchupLabel, 'Time Alpha vs Time Beta');
      expect(pending.killsScoreLabel, '32 x 18');
      expect(pending.gameLabel, 'Game #1');
      expect(pending.dotaMatchLabel, '#8123456789');
      expect(pending.formattedDuration, '40:15');

      final rejected = _buildSubmission(
        status: 'Rejected',
        rejectionReason: 'Lobby incorreto',
      );
      expect(rejected.isRejected, isTrue);
      expect(rejected.statusLabel, 'RECUSADO');
      expect(rejected.hasRejectionReason, isTrue);
      expect(rejected.rejectionReason, 'Lobby incorreto');
    });
  });

  group('SYNC-20261208-02 — Menu Torneios na Sidebar Admin e Telas de Pendência', () {
    testWidgets(
      'DesktopSidebar em modo Admin exibe menu Torneios com 2 sub-itens e badge de pendências',
      (tester) async {
        final previousProfile = TokenStorage.profileNotifier.value;
        final previousCount =
            AdminPendingResultsController.pendingCountNotifier.value;
        addTearDown(() {
          TokenStorage.profileNotifier.value = previousProfile;
          AdminPendingResultsController.pendingCountNotifier.value =
              previousCount;
          AppModeState.reset();
        });

        TokenStorage.profileNotifier.value = const LoginResponse(
          token: 'fake-token',
          userId: 'admin-1',
          email: 'admin@tsurus.gg',
          displayName: 'Admin',
          role: 'TournamentAdmin',
          isSteamLinked: true,
        );
        AppModeState.setMode(AppMode.admin);
        AdminPendingResultsController.pendingCountNotifier.value = 3;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: DesktopSidebar(
                currentRoute: '/admin/tournaments/pending-results',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Torneios'), findsOneWidget);
        expect(find.text('Criar Torneio'), findsOneWidget);
        expect(find.text('Pendências de Resultado'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
      },
    );

    testWidgets(
      'PendingResultsTable renderiza submissão pendente e aciona onApprove/onReject',
      (tester) async {
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        String? approvedId;
        String? rejectedId;
        final item = _buildSubmission();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PendingResultsTable(
                  submissions: [item],
                  onApprove: (s) => approvedId = s.id,
                  onReject: (s) => rejectedId = s.id,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tsurus Cup #5'), findsOneWidget);
        expect(find.text('Time Alpha vs Time Beta'), findsOneWidget);
        expect(find.text('PENDENTE'), findsOneWidget);

        await tester.tap(find.text('APROVAR'));
        await tester.pump();
        expect(approvedId, 'sub-1');

        await tester.tap(find.text('RECUSAR'));
        await tester.pump();
        expect(rejectedId, 'sub-1');
      },
    );

    testWidgets(
      'PendingResultMobileCard renderiza submissão pendente e aciona onApprove/onReject',
      (tester) async {
        tester.view.physicalSize = const Size(420, 840);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        String? approvedId;
        String? rejectedId;
        final item = _buildSubmission();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PendingResultMobileCard(
                  item: item,
                  onApprove: (s) => approvedId = s.id,
                  onReject: (s) => rejectedId = s.id,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tsurus Cup #5'), findsOneWidget);
        expect(find.text('Time Alpha vs Time Beta'), findsOneWidget);

        await tester.tap(find.text('APROVAR'));
        await tester.pump();
        expect(approvedId, 'sub-1');

        await tester.tap(find.text('RECUSAR'));
        await tester.pump();
        expect(rejectedId, 'sub-1');
      },
    );
  });
}
