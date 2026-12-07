import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/utils/auth_input_rules.dart';
import 'package:tournament_creator_front/features/auth/models/login_response.dart';
import 'package:tournament_creator_front/features/auth/models/twitch_link_status_dto.dart';
import 'package:tournament_creator_front/features/members/models/public_member_dto.dart';
import 'package:tournament_creator_front/features/player_stats/models/player_profile_summary_dto.dart';
import 'package:tournament_creator_front/features/tsurus_live/models/tsurus_live_dto.dart';

void main() {
  group('SYNC-20261206-01/02 — Tsurus Live & Twitch Contracts', () {
    test('ApiEndpoints exposes Twitch and Tsurus Live routes', () {
      expect(ApiEndpoints.authTwitch, endsWith('/auth/twitch'));
      expect(
        ApiEndpoints.adminClearUserTwitch('u-123'),
        endsWith('/auth/users/u-123/twitch'),
      );
      expect(ApiEndpoints.tsurusLiveOverview, endsWith('/live'));
    });

    test('TsurusLiveOverviewDto and TsurusStreamerDto parse liveNow, streamers and metadata', () {
      final startedTwoHoursAgo =
          DateTime.now().toUtc().subtract(const Duration(hours: 2, minutes: 15));
      final lastLiveThreeDaysAgo =
          DateTime.now().toUtc().subtract(const Duration(days: 3));

      final overview = TsurusLiveOverviewDto.fromJson({
        'isLiveStatusConfigured': true,
        'syncedAtUtc': '2026-12-06T03:00:00Z',
        'liveCount': 1,
        'totalStreamers': 2,
        'liveNow': [
          {
            'userId': 'u-1',
            'displayName': 'TsurusPlayer',
            'personaName': 'TsurusSteam',
            'avatarUrl': 'https://example.com/a.jpg',
            'steamId': '76561198000000001',
            'steamProfileUrl': 'https://steamcommunity.com/profiles/76561198000000001',
            'dotaFriendId': '12345678',
            'rankTier': 80,
            'leaderboardRank': 150,
            'roles': ['Carry', 'Mid'],
            'preferredRole': 'Carry',
            'twitchLogin': 'tsurus',
            'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
            'isLive': true,
            'streamTitle': 'Ranked Immortal | Treino Tsurus',
            'gameName': 'Dota 2',
            'viewerCount': 42,
            'startedAtUtc': startedTwoHoursAgo.toIso8601String(),
          },
        ],
        'streamers': [
          {
            'userId': 'u-1',
            'displayName': 'TsurusPlayer',
            'personaName': 'TsurusSteam',
            'rankTier': 80,
            'leaderboardRank': 150,
            'roles': ['Carry', 'Mid'],
            'preferredRole': 'Carry',
            'twitchLogin': 'tsurus',
            'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
            'isLive': true,
          },
          {
            'userId': 'u-2',
            'displayName': 'OfflinePlayer',
            'personaName': 'OfflinePlayer',
            'rankTier': null,
            'roles': <String>[],
            'twitchLogin': 'offline_guy',
            'twitchChannelUrl': '',
            'isLive': false,
            'lastLiveAtUtc': lastLiveThreeDaysAgo.toIso8601String(),
          },
        ],
      });

      expect(overview.isLiveStatusConfigured, isTrue);
      expect(overview.syncedAtUtc, isNotNull);
      expect(overview.liveCount, 1);
      expect(overview.totalStreamers, 2);
      expect(overview.liveNow, hasLength(1));
      expect(overview.streamers, hasLength(2));

      final live = overview.liveNow.first;
      expect(live.effectiveNickname, 'TsurusPlayer');
      expect(live.twitchDisplayHandle, 'twitch.tv/tsurus');
      expect(live.effectiveStreamTitle, 'Ranked Immortal | Treino Tsurus');
      expect(live.gameName, 'Dota 2');
      expect(live.viewerCount, 42);
      expect(live.formattedViewerCount, '42 assistindo');
      expect(live.formattedUptime, startsWith('há 2h'));
      expect(live.formattedOnlineDuration, startsWith('Online há 2h'));
      expect(live.statusLabel, 'AO VIVO');
      expect(live.hasGameName, isTrue);
      expect(live.profileRoute, '/players/TsurusPlayer');
      expect(live.effectiveDotaId, '12345678');
      expect(
        live.computedSteamProfileUrl,
        'https://steamcommunity.com/profiles/76561198000000001',
      );
      expect(live.openDotaUrl, 'https://www.opendota.com/players/12345678');

      final offline = overview.streamers[1];
      expect(offline.effectiveDotaId, isNull);
      expect(offline.computedSteamProfileUrl, isNull);
      expect(offline.openDotaUrl, isNull);
      expect(offline.twitchChannelUrl, 'https://www.twitch.tv/offline_guy');
      expect(offline.effectiveStreamTitle, 'Transmitindo na Twitch');
      expect(offline.formattedUptime, isNull);
      expect(offline.formattedOnlineDuration, isNull);
      expect(offline.formattedLastLive, 'Última live há 3d');
      expect(offline.statusLabel, 'OFFLINE');
      expect(offline.hasGameName, isFalse);
      expect(offline.profileRoute, '/players/OfflinePlayer');
      expect(offline.formattedViewerCount, isNull);
    });

    test('TwitchLinkStatusDto parses linked, unlinked and showInTsurusLive states', () {
      final linked = TwitchLinkStatusDto.fromJson({
        'userId': 'u-1',
        'twitchLogin': 'tsurus',
        'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
        'isTwitchLinked': true,
      });

      expect(linked.isTwitchLinked, isTrue);
      expect(linked.twitchLogin, 'tsurus');
      expect(linked.showInTsurusLive, isTrue);
      expect(linked.toProfilePatchJson(), {
        'twitchLogin': 'tsurus',
        'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
        'isTwitchLinked': true,
        'showInTsurusLive': true,
      });

      final hidden = TwitchLinkStatusDto.fromJson({
        'userId': 'u-1',
        'twitchLogin': 'tsurus',
        'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
        'isTwitchLinked': true,
        'showInTsurusLive': false,
      });

      expect(hidden.showInTsurusLive, isFalse);
      expect(hidden.toProfilePatchJson()['showInTsurusLive'], isFalse);

      final unlinked = TwitchLinkStatusDto.fromJson({
        'userId': 'u-1',
        'twitchLogin': null,
        'twitchChannelUrl': null,
        'isTwitchLinked': false,
      });

      expect(unlinked.isTwitchLinked, isFalse);
      expect(unlinked.twitchLogin, isNull);
      expect(unlinked.twitchChannelUrl, isNull);
      expect(unlinked.showInTsurusLive, isTrue);
    });

    test('LoginResponse preserves and serializes Twitch and showInTsurusLive fields', () {
      final profile = LoginResponse.fromJson({
        'userId': 'u-1',
        'email': 'u@test.com',
        'displayName': 'Player',
        'role': 'Player',
        'twitchLogin': 'my_stream',
        'twitchChannelUrl': 'https://www.twitch.tv/my_stream',
        'isTwitchLinked': true,
        'showInTsurusLive': false,
      });

      expect(profile.isTwitchLinked, isTrue);
      expect(profile.twitchLogin, 'my_stream');
      expect(profile.twitchChannelUrl, 'https://www.twitch.tv/my_stream');
      expect(profile.showInTsurusLive, isFalse);

      final serialized = profile.toJson();
      expect(serialized['twitchLogin'], 'my_stream');
      expect(serialized['isTwitchLinked'], isTrue);
      expect(serialized['showInTsurusLive'], isFalse);

      final updated = profile.copyWith(
        twitchLogin: 'other_stream',
        twitchChannelUrl: 'https://www.twitch.tv/other_stream',
        showInTsurusLive: true,
      );
      expect(updated.twitchLogin, 'other_stream');
      expect(updated.isTwitchLinked, isTrue);
      expect(updated.showInTsurusLive, isTrue);
    });

    test('PublicMemberDto parses optional Twitch fields', () {
      final withTwitch = PublicMemberDto.fromJson({
        'userId': 'u-1',
        'displayName': 'Streamer',
        'twitchLogin': 'tsurus',
        'twitchChannelUrl': 'https://www.twitch.tv/tsurus',
      });
      expect(withTwitch.isTwitchLinked, isTrue);
      expect(withTwitch.twitchLogin, 'tsurus');
      expect(withTwitch.twitchChannelUrl, 'https://www.twitch.tv/tsurus');

      final withoutTwitch = PublicMemberDto.fromJson({
        'userId': 'u-2',
        'displayName': 'NoStream',
      });
      expect(withoutTwitch.isTwitchLinked, isFalse);
      expect(withoutTwitch.twitchLogin, isNull);
    });

    test('SYNC-20261206-04 — AuthInputRules.validateTwitchChannel mirrors backend hardening', () {
      expect(AuthInputRules.validateTwitchChannel('tsurus'), isNull);
      expect(AuthInputRules.validateTwitchChannel('@tsurus'), isNull);
      expect(AuthInputRules.validateTwitchChannel('https://www.twitch.tv/tsurus_dota'), isNull);
      expect(AuthInputRules.validateTwitchChannel('twitch.tv/shhbequiet'), isNull);
      expect(AuthInputRules.validateTwitchChannel('https://m.twitch.tv/abc123'), isNull);

      expect(AuthInputRules.validateTwitchChannel('_invalido'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('ab'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('ftp://twitch.tv/abc'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('https://user:pass@twitch.tv/abc'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('https://twitch.tv:8080/abc'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('https://youtube.com/abc'), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('a' * 257), isNotNull);
      expect(AuthInputRules.validateTwitchChannel('tsurus\nline'), isNotNull);
    });

    test('SYNC-20261206-05 — PlayerProfileSummaryDto parses optional Twitch fields with fallback URL', () {
      final withTwitchLoginOnly = PlayerProfileSummaryDto.fromJson({
        'displayName': 'Master Admin',
        'twitchLogin': 'shhbequiet',
      });
      expect(withTwitchLoginOnly.twitchLogin, 'shhbequiet');
      expect(
        withTwitchLoginOnly.twitchChannelUrl,
        'https://www.twitch.tv/shhbequiet',
      );

      final withoutTwitch = PlayerProfileSummaryDto.fromJson({
        'displayName': 'NoStream',
      });
      expect(withoutTwitch.twitchLogin, isNull);
      expect(withoutTwitch.twitchChannelUrl, isNull);
    });
  });
}
