import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/network/tournament_webhook_event_dto.dart';
import 'package:tournament_creator_front/core/shared_widgets/shared_widgets.dart';
import 'package:tournament_creator_front/core/theme/theme.dart';
import 'package:tournament_creator_front/features/admin/tournaments/models/create_tournament_request.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_status.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/header/tournament_header_quick_actions.dart';

void main() {
  group('SYNC-20261208-04 — Datas do Torneio e Finalização Manual', () {
    test('CreateTournamentRequest envia startDateUtc em ISO-8601 UTC', () {
      final startDate = DateTime.utc(2026, 12, 20, 12, 0, 0);
      final req = CreateTournamentRequest(
        name: 'Tsurus Winter',
        type: 2,
        playoffFormat: 2,
        teamCount: 8,
        groupCount: 2,
        groupStageFormat: 2,
        playoffSeriesFormat: 3,
        grandFinalSeriesFormat: 5,
        enableDraftMode: true,
        startDateUtc: startDate,
      );

      final json = req.toJson();
      expect(json['startDateUtc'], startDate.toIso8601String());
    });

    test('TournamentDto e TournamentSummaryDto mapeiam startDateUtc/endDateUtc e canCompleteTournament', () {
      final dto = TournamentDto.fromJson({
        'id': 'tour-1',
        'name': 'Tsurus Cup',
        'status': 'Playoffs',
        'teamCount': 4,
        'formatType': 'DirectPlayoffs',
        'playoffFormat': 'SingleElimination',
        'championId': 'team-a',
        'championName': 'Time Alpha',
        'createdAtUtc': '2026-12-01T12:00:00Z',
        'startDateUtc': '2026-12-10T12:00:00Z',
        'endDateUtc': null,
      });

      expect(dto.startDateUtc, isNotNull);
      expect(dto.endDateUtc, isNull);
      expect(dto.periodSummaryLabel, contains('Início:'));
      expect(dto.periodSummaryLabel, contains('Término: Ainda não definido'));
      expect(dto.canCompleteTournament, isTrue);

      final summary = TournamentSummaryDto.fromJson({
        'id': 'tour-1',
        'name': 'Tsurus Cup',
        'status': 'Completed',
        'teamCount': 4,
        'formatType': 'DirectPlayoffs',
        'playoffFormat': 'SingleElimination',
        'createdAtUtc': '2026-12-01T12:00:00Z',
        'startDateUtc': '2026-12-10T12:00:00Z',
        'endDateUtc': '2026-12-15T18:00:00Z',
      });
      expect(summary.startDateUtc, isNotNull);
      expect(summary.endDateUtc, isNotNull);
      expect(summary.periodSummaryLabel, contains('Início:'));
      expect(summary.periodSummaryLabel, contains('Término: 15/12/2026'));
    });

    test('ApiEndpoints.tournamentComplete e SSE GrandFinalCompleted', () {
      expect(
        ApiEndpoints.tournamentComplete('tour-42'),
        endsWith('/tournaments/tour-42/complete'),
      );

      final evt = TournamentWebhookEventDto.fromJson({
        'TournamentId': 'tour-42',
        'TournamentName': 'Tsurus Cup',
        'EventType': 'GrandFinalCompleted',
        'Message': 'Grande Final encerrada!',
        'Version': 12,
        'Status': 'Playoffs',
        'TimestampUtc': '2026-12-08T05:00:00Z',
      });
      expect(evt.isHighlightEvent, isTrue);
      expect(evt.eventIcon, Icons.emoji_events_rounded);
    });

    testWidgets(
      'TournamentHeaderQuickActions exibe botão FINALIZAR TORNEIO apenas em Playoffs com campeão definido',
      (tester) async {
        bool completedTapped = false;

        final readyToComplete = TournamentDto(
          id: 'tour-1',
          name: 'Tsurus Cup',
          status: TournamentStatus.playoffs,
          teamCount: 4,
          formatType: 'DirectPlayoffs',
          playoffFormat: 'SingleElimination',
          championId: 'team-a',
          championName: 'Time Alpha',
          createdAtUtc: DateTime.utc(2026, 12, 1),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: TournamentHeaderQuickActions(
                tournament: readyToComplete,
                canManage: true,
                canAdvanceToPlayoffs: false,
                onRegisterAction: () {},
                onCloseRegistrations: () {},
                onStartTournament: () {},
                onCompleteTournament: () => completedTapped = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('FINALIZAR TORNEIO'), findsOneWidget);
        await tester.tap(find.text('FINALIZAR TORNEIO'));
        await tester.pump();
        expect(completedTapped, isTrue);

        // Sem campeão ainda: não exibe o botão
        final noChampion = TournamentDto(
          id: 'tour-1',
          name: 'Tsurus Cup',
          status: TournamentStatus.playoffs,
          teamCount: 4,
          formatType: 'DirectPlayoffs',
          playoffFormat: 'SingleElimination',
          createdAtUtc: DateTime.utc(2026, 12, 1),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: TournamentHeaderQuickActions(
                tournament: noChampion,
                canManage: true,
                canAdvanceToPlayoffs: false,
                onRegisterAction: () {},
                onCloseRegistrations: () {},
                onStartTournament: () {},
                onCompleteTournament: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('FINALIZAR TORNEIO'), findsNothing);
      },
    );

    testWidgets(
      'TournamentHeaderQuickActions não exibe TRAVAR CAMPEONATO quando torneio já está finalizado',
      (tester) async {
        final completedTournament = TournamentDto(
          id: 'tour-2',
          name: 'Tsurus Cup Finalizada',
          status: TournamentStatus.completed,
          teamCount: 4,
          formatType: 'DirectPlayoffs',
          playoffFormat: 'SingleElimination',
          championId: 'team-a',
          championName: 'Time Alpha',
          createdAtUtc: DateTime.utc(2026, 12, 1),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: TournamentHeaderQuickActions(
                tournament: completedTournament,
                canManage: true,
                canAdvanceToPlayoffs: false,
                onRegisterAction: () {},
                onCloseRegistrations: () {},
                onStartTournament: () {},
                onLockResults: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('TRAVAR CAMPEONATO'), findsNothing);
        expect(find.text('CAMPEONATO TRAVADO'), findsNothing);
        expect(find.text('FINALIZAR TORNEIO'), findsNothing);
      },
    );

    testWidgets(
      'AppTournamentCard exibe destaque de campeão em desktop e mobile sem overflow',
      (tester) async {
        final summary = TournamentSummaryDto(
          id: 'tour-3',
          name: 'Copa MD3 Teste 105541',
          status: TournamentStatus.completed,
          teamCount: 4,
          formatType: 'DirectPlayoffs',
          playoffFormat: 'SingleElimination',
          championId: 'team-3',
          championName: 'Time 3',
          createdAtUtc: DateTime.utc(2026, 12, 4),
          startDateUtc: DateTime.utc(2026, 12, 4),
          endDateUtc: DateTime.utc(2026, 12, 8),
        );

        // Desktop
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SizedBox(
                width: 1100,
                child: AppTournamentCard(tournament: summary),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CAMPEÃO DO TORNEIO'), findsOneWidget);
        expect(find.text('TIME 3'), findsOneWidget);

        // Mobile
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SizedBox(
                width: 400,
                child: AppTournamentCard(tournament: summary),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CAMPEÃO DO TORNEIO'), findsOneWidget);
        expect(find.text('TIME 3'), findsOneWidget);
      },
    );

    test(
      'SYNC-20261208-07 — resolveMediaUrl suporta URL absoluta R2 WebP e relativa local sem concatenar baseUrl',
      () {
        const r2Url =
            'https://pub-dff143f7588c4d3c9881741eb03d4d64.r2.dev/banners/abc123.webp';
        expect(ApiEndpoints.resolveMediaUrl(r2Url), r2Url);

        final relativeResolved =
            ApiEndpoints.resolveMediaUrl('/uploads/banners/abc123.webp');
        expect(relativeResolved, isNotNull);
        expect(relativeResolved, endsWith('/uploads/banners/abc123.webp'));
        expect(relativeResolved, isNot(contains('/api/v1/uploads')));

        expect(ApiEndpoints.resolveMediaUrl('javascript:alert(1)'), isNull);
        expect(
          ApiEndpoints.resolveMediaUrl('https://user:pass@evil.com/a.webp'),
          isNull,
        );

        final dto = TournamentDto.fromJson({
          'id': 'tour-r2',
          'name': 'Copa R2',
          'status': 'RegistrationOpen',
          'teamCount': 4,
          'bannerUrl': r2Url,
          'createdAtUtc': '2026-12-08T10:00:00Z',
          'startDateUtc': '2026-12-10T12:00:00Z',
        });
        expect(dto.hasBanner, isTrue);
        expect(dto.resolvedBannerUrl, r2Url);

        final req = CreateTournamentRequest(
          name: 'Copa R2',
          type: 1,
          playoffFormat: 1,
          teamCount: 4,
          groupCount: 1,
          groupStageFormat: 1,
          playoffSeriesFormat: 3,
          grandFinalSeriesFormat: 5,
          enableDraftMode: true,
          startDateUtc: DateTime.utc(2026, 12, 10, 12),
          bannerUrl: r2Url,
        );
        expect(req.toJson()['bannerUrl'], r2Url);
      },
    );
  });
}
