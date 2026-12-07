import '../../../core/utils/app_date_formatter.dart';

/// Card de streamer da comunidade Tsurus com identidade, link da Twitch e status ao vivo (`TsurusStreamerDto`).
class TsurusStreamerDto {
  final String userId;
  final String displayName;
  final String? personaName;
  final String? avatarUrl;
  final String? steamId;
  final String? steamProfileUrl;
  final String? dotaFriendId;
  final String twitchLogin;
  final String twitchChannelUrl;
  final bool isLive;
  final String? streamTitle;
  final String? gameName;
  final int? viewerCount;
  final DateTime? startedAtUtc;
  final DateTime? lastLiveAtUtc;

  const TsurusStreamerDto({
    required this.userId,
    required this.displayName,
    this.personaName,
    this.avatarUrl,
    this.steamId,
    this.steamProfileUrl,
    this.dotaFriendId,
    required this.twitchLogin,
    required this.twitchChannelUrl,
    this.isLive = false,
    this.streamTitle,
    this.gameName,
    this.viewerCount,
    this.startedAtUtc,
    this.lastLiveAtUtc,
  });

  /// Nome exibido: Nick da Plataforma (`displayName`) primeiro; fallback para Steam Persona.
  String get effectiveNickname {
    final platformNick = displayName.trim();
    if (platformNick.isNotEmpty) return platformNick;
    final persona = personaName?.trim();
    if (persona != null && persona.isNotEmpty) return persona;
    return 'Streamer';
  }

  /// Handle limpo da Twitch exibido no card.
  String get twitchDisplayHandle => 'twitch.tv/$twitchLogin';

  /// Rótulo pronto de status para Dumb UI.
  String get statusLabel => isLive ? 'AO VIVO' : 'OFFLINE';

  /// Indica se a transmissão possui categoria/jogo preenchido.
  bool get hasGameName => gameName != null && gameName!.trim().isNotEmpty;

  /// Rota canônica para o Perfil Tsurus do jogador.
  String get profileRoute => '/players/${Uri.encodeComponent(displayName)}';

  /// Dota Friend ID pronto para exibição/cópia no rodapé.
  String? get effectiveDotaId {
    final clean = dotaFriendId?.trim();
    if (clean != null && clean.isNotEmpty) return clean;
    return null;
  }

  /// URL direta da comunidade Steam.
  String? get computedSteamProfileUrl {
    final raw = steamProfileUrl?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    final sid = steamId?.trim();
    if (sid != null && sid.isNotEmpty) {
      return 'https://steamcommunity.com/profiles/$sid';
    }
    return null;
  }

  /// URL direta do perfil no OpenDota.
  String? get openDotaUrl {
    final fid = (dotaFriendId ?? steamId)?.trim();
    if (fid != null && fid.isNotEmpty) {
      return 'https://www.opendota.com/players/$fid';
    }
    return null;
  }

  /// Título da live com fallback limpo caso o backend ainda não envie `streamTitle`.
  String get effectiveStreamTitle {
    final clean = streamTitle?.trim();
    if (clean != null && clean.isNotEmpty) return clean;
    return 'Transmitindo na Twitch';
  }

  /// Tempo decorrido desde o início da live (`startedAtUtc`).
  String? get formattedUptime {
    final started = startedAtUtc;
    if (started == null) return null;
    final diff = DateTime.now().toUtc().difference(started.toUtc());
    if (diff.isNegative || diff.inMinutes < 1) return 'agora';
    if (diff.inHours >= 1) {
      final mins = diff.inMinutes % 60;
      return mins > 0 ? 'há ${diff.inHours}h ${mins}m' : 'há ${diff.inHours}h';
    }
    return 'há ${diff.inMinutes}m';
  }

  /// Rótulo completo de duração online para cards (`Online agora`, `Online há 20m`, `Online há 2h 15m`).
  String? get formattedOnlineDuration {
    final uptime = formattedUptime;
    if (uptime == null) return null;
    return uptime == 'agora' ? 'Online agora' : 'Online $uptime';
  }

  /// Rótulo formatado da última transmissão detectada (`lastLiveAtUtc`).
  String? get formattedLastLive {
    final last = lastLiveAtUtc;
    if (last == null) return null;
    final diff = DateTime.now().toUtc().difference(last.toUtc());
    if (diff.isNegative || diff.inMinutes < 1) return 'Última live agora';
    if (diff.inHours < 1) return 'Última live há ${diff.inMinutes}m';
    if (diff.inDays < 1) return 'Última live há ${diff.inHours}h';
    if (diff.inDays < 30) return 'Última live há ${diff.inDays}d';
    return 'Última live em ${AppDateFormatter.formatDate(last)}';
  }

  /// Contagem formatada de espectadores ao vivo.
  String? get formattedViewerCount {
    if (viewerCount == null) return null;
    return '$viewerCount assistindo';
  }

  factory TsurusStreamerDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawViewers = target['viewerCount'] ?? target['ViewerCount'];
    final parsedViewers = rawViewers is int
        ? rawViewers
        : int.tryParse(rawViewers?.toString() ?? '');

    final twitchLogin =
        (target['twitchLogin'] ?? target['TwitchLogin'])?.toString().trim() ??
            '';
    final rawUrl = (target['twitchChannelUrl'] ?? target['TwitchChannelUrl'])
        ?.toString()
        .trim();
    final twitchChannelUrl = (rawUrl != null && rawUrl.isNotEmpty)
        ? rawUrl
        : (twitchLogin.isNotEmpty ? 'https://www.twitch.tv/$twitchLogin' : '');

    final rawIsLive = target['isLive'] ?? target['IsLive'];
    final bool isLive = rawIsLive == true ||
        rawIsLive?.toString().toLowerCase() == 'true';

    final rawTitle =
        (target['streamTitle'] ?? target['StreamTitle'])?.toString().trim();
    final rawGame =
        (target['gameName'] ?? target['GameName'])?.toString().trim();

    return TsurusStreamerDto(
      userId: (target['userId'] ?? target['UserId'])?.toString() ?? '',
      displayName:
          (target['displayName'] ?? target['DisplayName'])?.toString() ??
              'Streamer',
      personaName:
          (target['personaName'] ?? target['PersonaName'])?.toString(),
      avatarUrl: (target['avatarUrl'] ?? target['AvatarUrl'])?.toString(),
      steamId: (target['steamId'] ?? target['SteamId'])?.toString(),
      steamProfileUrl:
          (target['steamProfileUrl'] ?? target['SteamProfileUrl'])?.toString(),
      dotaFriendId:
          (target['dotaFriendId'] ?? target['DotaFriendId'])?.toString(),
      twitchLogin: twitchLogin,
      twitchChannelUrl: twitchChannelUrl,
      isLive: isLive,
      streamTitle: (rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : null,
      gameName: (rawGame != null && rawGame.isNotEmpty) ? rawGame : null,
      viewerCount: parsedViewers,
      startedAtUtc: AppDateFormatter.tryParse(
        target['startedAtUtc'] ?? target['StartedAtUtc'],
      ),
      lastLiveAtUtc: AppDateFormatter.tryParse(
        target['lastLiveAtUtc'] ?? target['LastLiveAtUtc'],
      ),
    );
  }
}

/// Payload completo da aba Tsurus Live (`GET /api/v1/live` / `/live/overview`).
class TsurusLiveOverviewDto {
  final bool isLiveStatusConfigured;
  final DateTime? syncedAtUtc;
  final int liveCount;
  final int totalStreamers;
  final List<TsurusStreamerDto> liveNow;
  final List<TsurusStreamerDto> streamers;

  const TsurusLiveOverviewDto({
    required this.isLiveStatusConfigured,
    this.syncedAtUtc,
    this.liveCount = 0,
    this.totalStreamers = 0,
    this.liveNow = const [],
    this.streamers = const [],
  });

  factory TsurusLiveOverviewDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawConfigured =
        target['isLiveStatusConfigured'] ?? target['IsLiveStatusConfigured'];
    final bool isConfigured = rawConfigured == null
        ? true
        : (rawConfigured == true ||
            rawConfigured.toString().toLowerCase() == 'true');

    final rawLiveCount = target['liveCount'] ?? target['LiveCount'];
    final int liveCount = rawLiveCount is int
        ? rawLiveCount
        : int.tryParse(rawLiveCount?.toString() ?? '') ?? 0;

    final rawTotal = target['totalStreamers'] ?? target['TotalStreamers'];
    final int totalStreamers = rawTotal is int
        ? rawTotal
        : int.tryParse(rawTotal?.toString() ?? '') ?? 0;

    final rawLiveNow = target['liveNow'] ?? target['LiveNow'];
    final List<TsurusStreamerDto> liveNow = rawLiveNow is List
        ? rawLiveNow
            .whereType<Map<String, dynamic>>()
            .map(TsurusStreamerDto.fromJson)
            .toList(growable: false)
        : const [];

    final rawStreamers = target['streamers'] ?? target['Streamers'];
    final List<TsurusStreamerDto> streamers = rawStreamers is List
        ? rawStreamers
            .whereType<Map<String, dynamic>>()
            .map(TsurusStreamerDto.fromJson)
            .toList(growable: false)
        : const [];

    return TsurusLiveOverviewDto(
      isLiveStatusConfigured: isConfigured,
      syncedAtUtc: AppDateFormatter.tryParse(
        target['syncedAtUtc'] ?? target['SyncedAtUtc'],
      ),
      liveCount: liveCount,
      totalStreamers: totalStreamers,
      liveNow: liveNow,
      streamers: streamers,
    );
  }
}
