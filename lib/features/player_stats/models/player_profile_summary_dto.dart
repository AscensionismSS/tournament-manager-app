import '../../../../core/utils/dota_rank_helper.dart';

/// Aba ativa da tela de estatísticas do jogador.
enum PlayerStatsTab {
  overview('overview', 'Perfil & Partidas'),
  titles('titles', 'Títulos');

  final String slug;
  final String label;

  const PlayerStatsTab(this.slug, this.label);

  static PlayerStatsTab fromSlug(String? slug) {
    if (slug == null) return PlayerStatsTab.overview;
    final clean = slug.trim().toLowerCase();
    if (clean == 'titles') return PlayerStatsTab.titles;
    return PlayerStatsTab.overview;
  }
}

/// Perfil público competitivo do jogador (Tournaments.Contracts/Players/PlayerProfileSummaryDto).
class PlayerProfileSummaryDto {
  final String displayName;
  final String? personaName;
  final String? avatarUrl;
  final String? steamId;
  final String? steamProfileUrl;
  final String? dotaFriendId;
  final int? rankTier;
  final int? leaderboardRank;
  final List<String> roles;
  final String? preferredRole;
  final String? twitchLogin;
  final String? twitchChannelUrl;

  const PlayerProfileSummaryDto({
    required this.displayName,
    this.personaName,
    this.avatarUrl,
    this.steamId,
    this.steamProfileUrl,
    this.dotaFriendId,
    this.rankTier,
    this.leaderboardRank,
    this.roles = const [],
    this.preferredRole,
    this.twitchLogin,
    this.twitchChannelUrl,
  });

  factory PlayerProfileSummaryDto.fromJson(Map<String, dynamic> json) {
    final rawLogin =
        (json['twitchLogin'] ?? json['TwitchLogin'])?.toString().trim();
    final String? twitchLogin =
        (rawLogin != null && rawLogin.isNotEmpty) ? rawLogin : null;
    final rawTwitchUrl =
        (json['twitchChannelUrl'] ?? json['TwitchChannelUrl'])
            ?.toString()
            .trim();
    final String? twitchChannelUrl =
        (rawTwitchUrl != null && rawTwitchUrl.isNotEmpty)
            ? rawTwitchUrl
            : (twitchLogin != null
                ? 'https://www.twitch.tv/${Uri.encodeComponent(twitchLogin)}'
                : null);

    return PlayerProfileSummaryDto(
      displayName: json['displayName']?.toString() ?? 'Jogador',
      personaName: json['personaName']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      steamId: json['steamId']?.toString(),
      steamProfileUrl: json['steamProfileUrl']?.toString(),
      dotaFriendId: json['dotaFriendId']?.toString(),
      rankTier: (json['rankTier'] as num?)?.toInt(),
      leaderboardRank: (json['leaderboardRank'] as num?)?.toInt(),
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      preferredRole: json['preferredRole']?.toString(),
      twitchLogin: twitchLogin,
      twitchChannelUrl: twitchChannelUrl,
    );
  }

  String get effectiveNickname {
    final platformNick = displayName.trim();
    if (platformNick.isNotEmpty) return platformNick;
    final persona = personaName?.trim();
    if (persona != null && persona.isNotEmpty) return persona;
    return 'Jogador';
  }

  String get rankDetail => DotaRankHelper.formatRankDetail(
        rankTier: rankTier,
        leaderboardRank: leaderboardRank,
      );

  int get rankStars => DotaRankHelper.parseRankStars(rankTier);

  String? get openDotaUrl {
    final friendId = dotaFriendId?.trim();
    if (friendId == null || friendId.isEmpty) return null;
    return 'https://www.opendota.com/players/${Uri.encodeComponent(friendId)}';
  }
}

/// Opção de torneio disponível para filtro de escopo (PlayerTournamentOptionDto).
class PlayerTournamentOptionDto {
  final String tournamentId;
  final String tournamentName;

  const PlayerTournamentOptionDto({
    required this.tournamentId,
    required this.tournamentName,
  });

  factory PlayerTournamentOptionDto.fromJson(Map<String, dynamic> json) {
    return PlayerTournamentOptionDto(
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? 'Torneio',
    );
  }
}
