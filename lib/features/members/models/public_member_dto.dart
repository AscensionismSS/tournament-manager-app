import '../../../../core/utils/dota_rank_helper.dart';

/// Contrato público (Context-Specific DTO) para listagem no diretório de jogadores e seleção no draft.
/// Expõe exclusivamente dados competitivos públicos — sem e-mail, cargo administrativo, status de conta ou flags internas.
class PublicMemberDto {
  final String userId;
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

  const PublicMemberDto({
    required this.userId,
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

  /// Nome exibido: Nick da Plataforma (displayName) primeiro; fallback para Steam Persona
  String get effectiveNickname {
    final platformNick = displayName.trim();
    if (platformNick.isNotEmpty) return platformNick;
    final persona = personaName?.trim();
    if (persona != null && persona.isNotEmpty) return persona;
    return 'Jogador';
  }

  /// Iniciais para fallback de avatar
  String get initials {
    final clean = effectiveNickname.trim();
    if (clean.isEmpty) return '?';
    final parts = clean.split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Verifica se possui Steam vinculada
  bool get isSteamLinked => steamId != null && steamId!.trim().isNotEmpty;

  /// Verifica se possui canal da Twitch vinculado
  bool get isTwitchLinked => twitchLogin != null && twitchLogin!.trim().isNotEmpty;

  /// Tier numérico da Valve (0 a 8)
  int get tierNumber => DotaRankHelper.parseTierNumber(rankTier);

  /// Estrelas da medalha (1 a 5)
  int get rankStars => DotaRankHelper.parseRankStars(rankTier);

  /// Nome formatado da medalha
  String get rankDetail => DotaRankHelper.formatRankDetail(
        rankTier: rankTier,
        leaderboardRank: leaderboardRank,
      );

  /// URL direta do perfil no OpenDota
  String? get openDotaUrl {
    final fid = dotaFriendId ?? steamId;
    if (fid != null && fid.isNotEmpty) {
      return 'https://www.opendota.com/players/$fid';
    }
    return null;
  }

  /// URL direta da comunidade Steam
  String? get computedSteamProfileUrl {
    if (steamProfileUrl != null && steamProfileUrl!.trim().isNotEmpty) {
      return steamProfileUrl!.trim();
    }
    if (steamId != null && steamId!.trim().isNotEmpty) {
      return 'https://steamcommunity.com/profiles/${steamId!.trim()}';
    }
    return null;
  }

  factory PublicMemberDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? (json['data'] as Map<String, dynamic>)
        : json;

    final rawRoles = target['roles'];
    List<String> parsedRoles = [];
    if (rawRoles is List) {
      parsedRoles = rawRoles.map((e) => e.toString()).toList();
    }

    final rawRankTier = target['rankTier'];
    final parsedRankTier = rawRankTier is int
        ? rawRankTier
        : int.tryParse(rawRankTier?.toString() ?? '');

    final rawLeaderboard = target['leaderboardRank'];
    final parsedLeaderboard = rawLeaderboard is int
        ? rawLeaderboard
        : int.tryParse(rawLeaderboard?.toString() ?? '');

    final rawTwitchLogin =
        (target['twitchLogin'] ?? target['TwitchLogin'])?.toString().trim();
    final parsedTwitchLogin =
        (rawTwitchLogin != null && rawTwitchLogin.isNotEmpty)
            ? rawTwitchLogin
            : null;
    final rawTwitchUrl =
        (target['twitchChannelUrl'] ?? target['TwitchChannelUrl'])
            ?.toString()
            .trim();
    final parsedTwitchUrl = (rawTwitchUrl != null && rawTwitchUrl.isNotEmpty)
        ? rawTwitchUrl
        : null;

    return PublicMemberDto(
      userId: target['userId']?.toString() ?? '',
      displayName: target['displayName']?.toString() ?? 'Jogador',
      personaName: target['personaName']?.toString(),
      avatarUrl: target['avatarUrl']?.toString(),
      steamId: target['steamId']?.toString(),
      steamProfileUrl: target['steamProfileUrl']?.toString(),
      dotaFriendId: target['dotaFriendId']?.toString(),
      rankTier: parsedRankTier,
      leaderboardRank: parsedLeaderboard,
      roles: parsedRoles,
      preferredRole: target['preferredRole']?.toString(),
      twitchLogin: parsedTwitchLogin,
      twitchChannelUrl: parsedTwitchUrl,
    );
  }
}
