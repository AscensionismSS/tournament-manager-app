import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/network/tournament_webhook_event_dto.dart';
import 'package:tournament_creator_front/features/auth/models/login_request.dart';
import 'package:tournament_creator_front/features/members/models/recovery_request_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_summary_dto.dart';

void main() {
  group('API Contract Sync Regressions', () {
    test('TournamentWebhookEventDto handles empty DraftCompleted name and SecuritySettingsUpdated dedupKey', () {
      final draftCompleted = TournamentWebhookEventDto.fromJson({
        'TournamentId': 't-1',
        'TournamentName': '',
        'EventType': 'DraftCompleted',
        'Message': 'Draft concluído',
        'Version': 4,
        'Status': 'InProgress',
        'TimestampUtc': '2026-12-02T00:00:00Z',
      });

      expect(draftCompleted.tournamentName, 'Campeonato');
      expect(draftCompleted.isHighlightEvent, isTrue);
      expect(draftCompleted.eventIcon, Icons.how_to_reg_rounded);

      final sec1 = TournamentWebhookEventDto.fromJson({
        'TournamentId': '00000000-0000-0000-0000-000000000000',
        'TournamentName': 'Sistema',
        'EventType': 'SecuritySettingsUpdated',
        'Message': 'Trava 1',
        'Version': 1,
        'Status': 'System',
        'TimestampUtc': '2026-12-02T00:00:01Z',
      });
      final sec2 = TournamentWebhookEventDto.fromJson({
        'TournamentId': '00000000-0000-0000-0000-000000000000',
        'TournamentName': 'Sistema',
        'EventType': 'SecuritySettingsUpdated',
        'Message': 'Trava 2',
        'Version': 1,
        'Status': 'System',
        'TimestampUtc': '2026-12-02T00:00:05Z',
      });

      expect(sec1.dedupKey, isNot(sec2.dedupKey));
    });

    test('RecoveryRequestDto respects expiresAtUtc for isExpired and isPending', () {
      final expired = RecoveryRequestDto.fromJson({
        'id': 'r1',
        'userId': 'u1',
        'displayName': 'Player1',
        'email': 'p1@test.com',
        'type': 'SteamUnlockRequest',
        'createdAtUtc': '2026-01-01T00:00:00Z',
        'expiresAtUtc': '2026-01-02T00:00:00Z',
        'isUsed': false,
      });

      expect(expired.isExpired, isTrue);
      expect(expired.isPending, isFalse);

      final active = RecoveryRequestDto.fromJson({
        'id': 'r2',
        'userId': 'u2',
        'displayName': 'Player2',
        'email': 'p2@test.com',
        'type': 'SteamUnlockRequest',
        'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
        'expiresAtUtc': DateTime.now().toUtc().add(const Duration(hours: 2)).toIso8601String(),
        'isUsed': false,
      });

      expect(active.isExpired, isFalse);
      expect(active.isPending, isTrue);
    });

    test('MatchSeriesSummaryDto handles ReadyToPlay and Canceled statuses', () {
      final ready = MatchSeriesSummaryDto.fromJson({
        'id': 's1',
        'slotCode': 'QF1',
        'status': 'ReadyToPlay',
      });
      expect(ready.isReadyToPlay, isTrue);
      expect(ready.isPending, isTrue);
      expect(ready.statusBadgeLabel, 'PRONTO');

      final canceled = MatchSeriesSummaryDto.fromJson({
        'id': 's2',
        'slotCode': 'QF2',
        'status': 'Canceled',
      });
      expect(canceled.isCanceled, isTrue);
      expect(canceled.isPending, isFalse);
      expect(canceled.statusBadgeLabel, 'CANCELADA');
    });

    test('LoginRequest.toJson sends only identifier and password', () {
      const req = LoginRequest(identifier: '  user@test.com ', password: 'secret');
      expect(req.toJson(), {
        'identifier': 'user@test.com',
        'password': 'secret',
      });
    });

    test('ApiEndpoints.draftPoolPlayer formats route with optional expectedVersion', () {
      expect(
        ApiEndpoints.draftPoolPlayer('sess-1', 'p-1'),
        endsWith('/draft/sess-1/pool/p-1'),
      );
      expect(
        ApiEndpoints.draftPoolPlayer('sess-1', 'p-1', expectedVersion: 7),
        endsWith('/draft/sess-1/pool/p-1?expectedVersion=7'),
      );
    });
  });
}
