import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tournament_creator_front/core/navigation/app_router.dart';
import 'package:tournament_creator_front/core/network/signalr_service.dart';
import 'package:tournament_creator_front/core/network/sse_connector_io.dart';
import 'package:tournament_creator_front/core/utils/safe_url_launcher.dart';
import 'package:tournament_creator_front/features/pro_matches/models/pro_matches_dto.dart';
import 'package:tournament_creator_front/features/tournaments/controllers/tournament_details_controller.dart';
import 'package:tournament_creator_front/features/tournaments/models/player_game_stats_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_dto.dart';

class _FakeSseHttpClient extends http.BaseClient {
  final Future<http.StreamedResponse> Function(http.BaseRequest request, int callIndex) handler;
  int sendCount = 0;
  int closeCount = 0;
  final List<http.BaseRequest> capturedRequests = [];

  _FakeSseHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    sendCount++;
    capturedRequests.add(request);
    return handler(request, sendCount);
  }

  @override
  void close() {
    closeCount++;
    super.close();
  }
}

void main() {
  group('SafeUrlLauncher & ProStreamLinkDto URL hardening', () {
    test('allows HTTPS URLs for whitelisted gaming and stream domains', () {
      const validUrls = [
        'https://twitch.tv/esl_dota2',
        'https://www.twitch.tv/esl_dota2',
        'https://m.twitch.tv/esl_dota2',
        'https://youtube.com/watch?v=abc123',
        'https://www.youtube.com/watch?v=abc123',
        'https://youtu.be/abc123',
        'https://kick.com/streamer',
        'https://www.kick.com/streamer',
        'https://steamcommunity.com/profiles/76561198000000000',
        'https://www.opendota.com/players/12345',
        'https://www.dotabuff.com/players/12345',
        'https://stratz.com/players/12345',
      ];

      for (final url in validUrls) {
        expect(
          SafeUrlLauncher.isAllowedUrl(url),
          isTrue,
          reason: 'Expected allowed URL: $url',
        );
        final dto = ProStreamLinkDto(
          platform: 'Twitch',
          language: 'pt',
          languageLabel: 'PT-BR',
          isOfficial: true,
          isMain: true,
          url: url,
        );
        expect(dto.hasValidUrl, isTrue, reason: 'Expected valid stream URL: $url');
      }
    });

    test('rejects HTTP, javascript:, userInfo, empty, and lookalike/untrusted domains', () {
      const invalidUrls = [
        '',
        '   ',
        'http://www.twitch.tv/esl_dota2',
        'http://youtube.com/watch?v=abc',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https://user:pass@twitch.tv/esl_dota2',
        'https://evil.com/twitch.tv',
        'https://eviltwitch.tv/channel',
        'https://twitch.tv.evil.com/channel',
        'https://notyoutube.com/watch?v=1',
      ];

      for (final url in invalidUrls) {
        expect(
          SafeUrlLauncher.isAllowedUrl(url),
          isFalse,
          reason: 'Expected rejected URL: $url',
        );
        final dto = ProStreamLinkDto(
          platform: 'Twitch',
          language: 'pt',
          languageLabel: 'PT-BR',
          isOfficial: false,
          isMain: false,
          url: url,
        );
        expect(dto.hasValidUrl, isFalse, reason: 'Expected rejected stream URL: $url');
      }
    });
  });

  group('SSE Connector IO hardening', () {
    test('computeSseReconnectDelay follows exponential backoff capped at 30s', () {
      expect(computeSseReconnectDelay(-1), const Duration(seconds: 2));
      expect(computeSseReconnectDelay(0), const Duration(seconds: 2));
      expect(computeSseReconnectDelay(1), const Duration(seconds: 4));
      expect(computeSseReconnectDelay(2), const Duration(seconds: 8));
      expect(computeSseReconnectDelay(3), const Duration(seconds: 16));
      expect(computeSseReconnectDelay(4), const Duration(seconds: 30));
      expect(computeSseReconnectDelay(5), const Duration(seconds: 30));
      expect(computeSseReconnectDelay(10), const Duration(seconds: 30));
    });

    test('sends Authorization Bearer header without access_token in query string', () async {
      final streamCtrl = StreamController<List<int>>();
      final client = _FakeSseHttpClient((_, __) async {
        return http.StreamedResponse(streamCtrl.stream, 200);
      });

      final events = <String>[];
      final sub = connectSseStreamWithClient(
        'https://api.example.com/api/v1/tournaments/events',
        clientFactory: () => client,
        tokenProvider: () async => 'jwt-secret-token',
      ).listen(events.add);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(client.capturedRequests, hasLength(1));

      final req = client.capturedRequests.first;
      expect(req.url.queryParameters.containsKey('access_token'), isFalse);
      expect(req.url.toString(), 'https://api.example.com/api/v1/tournaments/events');
      expect(req.headers['Authorization'], 'Bearer jwt-secret-token');

      streamCtrl.add(utf8.encode('data: {"eventType":"Updated"}\n\n'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(events, ['{"eventType":"Updated"}']);

      await sub.cancel();
      await streamCtrl.close();
      expect(client.closeCount, greaterThanOrEqualTo(1));
    });

    test('stops immediately without reconnecting on HTTP 401 and HTTP 403', () async {
      for (final statusCode in [401, 403]) {
        int factoryCalls = 0;
        final clients = <_FakeSseHttpClient>[];

        final streamDone = Completer<void>();
        final sub = connectSseStreamWithClient(
          'https://api.example.com/api/v1/tournaments/events',
          clientFactory: () {
            factoryCalls++;
            final c = _FakeSseHttpClient((_, __) async {
              return http.StreamedResponse(const Stream.empty(), statusCode);
            });
            clients.add(c);
            return c;
          },
          tokenProvider: () async => 'expired-token',
          backoffStrategy: (_) => const Duration(milliseconds: 10),
        ).listen(
          (_) {},
          onDone: () {
            if (!streamDone.isCompleted) streamDone.complete();
          },
        );

        await streamDone.future.timeout(const Duration(seconds: 1));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(factoryCalls, 1, reason: 'HTTP $statusCode must not reconnect');
        expect(clients.single.closeCount, greaterThanOrEqualTo(1));
        await sub.cancel();
      }
    });

    test('HTTP 500 triggers backoff reconnect and cancel cleans up without leaks', () async {
      int factoryCalls = 0;
      final clients = <_FakeSseHttpClient>[];

      final sub = connectSseStreamWithClient(
        'https://api.example.com/api/v1/tournaments/events',
        clientFactory: () {
          factoryCalls++;
          final c = _FakeSseHttpClient((_, __) async {
            return http.StreamedResponse(const Stream.empty(), 500);
          });
          clients.add(c);
          return c;
        },
        tokenProvider: () async => 'valid-token',
        backoffStrategy: (_) => const Duration(milliseconds: 15),
      ).listen((_) {});

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(factoryCalls, greaterThanOrEqualTo(2));

      final callsBeforeCancel = factoryCalls;
      await sub.cancel();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(factoryCalls, callsBeforeCancel);
      expect(clients.every((c) => c.closeCount >= 1), isTrue);
    });
  });

  group('SignalRService & TournamentDetailsController lifecycle hardening', () {
    tearDown(() async {
      await SignalRService.instance.stop();
    });

    test('SignalRService.stop clears joined groups deterministically', () async {
      await SignalRService.instance.joinTournamentDraft('t-hardening-1');
      expect(SignalRService.instance.joinedTournamentIdsForTest, {'t-hardening-1'});

      await SignalRService.instance.stop();
      expect(SignalRService.instance.joinedTournamentIdsForTest, isEmpty);
    });

    test('TournamentDetailsController disposes cleanly without pending draft leak', () async {
      final controller = TournamentDetailsController(tournamentId: 't-hardening-2');
      controller.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
  });

  group('Onda 2: AppRouter Redirect Validation & Contract Cleanup', () {
    test('AppRouter.resolveTournamentRedirect validates tab/from and encodes id', () {
      expect(
        AppRouter.resolveTournamentRedirect(
          tournamentId: 'tourney-1',
          rawTab: 'teams',
          rawFrom: 'admin',
        ),
        '/tournaments/tourney-1/teams?from=admin',
      );
      expect(
        AppRouter.resolveTournamentRedirect(
          tournamentId: 'tourney-1',
          rawTab: '../../admin',
          rawFrom: 'evil&x=1',
        ),
        '/tournaments/tourney-1/overview',
      );
      expect(
        AppRouter.resolveTournamentRedirect(
          tournamentId: 'tourney 1',
          rawTab: 'playoffs',
        ),
        '/tournaments/tourney%201/playoffs',
      );
    });

    test('AppRouter.resolvePlayerMeRedirect validates tab and omits empty query', () {
      expect(AppRouter.resolvePlayerMeRedirect(), '/profile');
      expect(AppRouter.resolvePlayerMeRedirect(rawTab: '   '), '/profile');
      expect(
        AppRouter.resolvePlayerMeRedirect(rawTab: 'overview'),
        '/profile?tab=overview',
      );
      expect(
        AppRouter.resolvePlayerMeRedirect(rawTab: 'titles'),
        '/profile?tab=overview',
      );
      expect(
        AppRouter.resolvePlayerMeRedirect(rawTab: '../../admin?x=1'),
        '/profile?tab=overview',
      );
    });

    test('PlayerGameStatsDto.fromJson parses canonical camelCase keys strictly', () {
      final dto = PlayerGameStatsDto.fromJson({
        'playerId': 'p-1',
        'teamId': 't-1',
        'heroId': 14,
        'heroName': 'npc_dota_hero_pudge',
        'kills': 8,
        'deaths': 3,
        'assists': 12,
        'netWorth': 15400,
        'goldPerMinute': 450,
        'experiencePerMinute': 520,
        'itemIds': [1, 36, 108],
        'itemNames': ['blink', 'magic_wand', 'ultimate_scepter'],
        'backpackNames': ['tpscroll'],
        'neutralItem': 'philosophers_stone',
        'neutralItems': ['philosophers_stone'],
        'jungleBuff': 'item_enhancement_alert',
        'jungleBuffs': ['item_enhancement_alert'],
        'hasAghanimScepter': true,
        'hasAghanimShard': false,
        'wardsPlaced': 5,
        'wardsDestroyed': 2,
        'towerDamage': 1200,
        'heroDamage': 22000,
        'heroHealing': 400,
        'playerName': 'Dendi',
        'steamName': 'Dendi_Steam',
      });

      expect(dto.playerId, 'p-1');
      expect(dto.heroId, 14);
      expect(dto.goldPerMinute, 450);
      expect(dto.experiencePerMinute, 520);
      expect(dto.itemIds, [1, 36, 108]);
      expect(dto.hasAghanimScepter, isTrue);
      expect(dto.wardsPlaced, 5);
      expect(dto.towerDamage, 1200);
      expect(dto.playerName, 'Dendi');
      expect(dto.steamName, 'Dendi_Steam');

      // Legacy PT-BR/snake_case keys are no longer accepted
      final legacyDto = PlayerGameStatsDto.fromJson({
        'playerId': 'p-2',
        'teamId': 't-1',
        'heroId': 1,
        'gpm': 999,
        'xpm': 888,
        'danoHerois': 50000,
        'nome': 'LegacyName',
      });
      expect(legacyDto.goldPerMinute, 0);
      expect(legacyDto.experiencePerMinute, 0);
      expect(legacyDto.heroDamage, 0);
      expect(legacyDto.playerName, isNull);
    });

    test('TournamentDto.periodSummaryLabel uses createdAtUtc without dead "Datas a definir"', () {
      final dto = TournamentDto.fromJson({
        'id': 't-100',
        'name': 'Copa Tsurus',
        'status': 'RegistrationOpen',
        'teamCount': 8,
        'formatType': 'DirectPlayoffs',
        'playoffFormat': 'SingleElimination',
        'createdAtUtc': '2026-12-07T12:00:00Z',
      });

      expect(dto.periodSummaryLabel, startsWith('Criado em '));
      expect(dto.periodSummaryLabel, isNot('Datas a definir'));
    });
  });
}
