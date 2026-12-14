import '../../../core/utils/app_date_formatter.dart';

/// DTO oficial de resposta de autenticação (AuthResponseDto) retornado pelo backend.
class LoginResponse {
  final String userId;
  final String email;
  final String displayName;
  final String role; // "Player", "TournamentAdmin", "SuperAdmin"
  final String token;
  final DateTime? expiresAtUtc;
  final String? refreshToken;
  final DateTime? refreshTokenExpiresAtUtc;
  final bool isSteamLinked;
  final bool isSteamLocked;
  final String? steamId;
  final String? dotaRankTier;
  final int? dotaLeaderboardRank;
  final String? dotaPersonaName;
  final String? dotaAvatarUrl;
  final List<String> roles;
  final String? preferredRole;
  final String? preferredLandingPage; // "Player" | "Admin"
  final bool isRootOwner;
  final String? twitchLogin;
  final String? twitchChannelUrl;
  final bool isTwitchLinked;
  final bool showInTsurusLive;

  const LoginResponse({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.token,
    this.expiresAtUtc,
    this.refreshToken,
    this.refreshTokenExpiresAtUtc,
    this.isSteamLinked = false,
    this.isSteamLocked = false,
    this.steamId,
    this.dotaRankTier,
    this.dotaLeaderboardRank,
    this.dotaPersonaName,
    this.dotaAvatarUrl,
    this.roles = const [],
    this.preferredRole,
    this.preferredLandingPage = 'Player',
    this.isRootOwner = false,
    this.twitchLogin,
    this.twitchChannelUrl,
    this.isTwitchLinked = false,
    this.showInTsurusLive = true,
  });

  /// Permissão de Gestão: SuperAdmin ou TournamentAdmin
  bool get canManageTournaments =>
      role == 'SuperAdmin' || role == 'TournamentAdmin';

  bool get isSuperAdmin => role == 'SuperAdmin';
  bool get isPlayer => role == 'User' || role == 'Player';
  bool get isAdminRole => role == 'SuperAdmin' || role == 'TournamentAdmin';

  /// Preferência de Abertura Inicial (Player ou Admin)
  bool get prefersAdminLanding =>
      (preferredLandingPage ?? '').toLowerCase() == 'admin';

  /// Nome amigável para saudações na interface (prioriza displayName da plataforma, fallback para nick da Steam).
  String get greetingName {
    final nick = displayName.trim();
    if (nick.isNotEmpty) return nick;
    return dotaPersonaName?.trim() ?? '';
  }

  LoginResponse copyWith({
    String? userId,
    String? email,
    String? displayName,
    String? role,
    String? token,
    DateTime? expiresAtUtc,
    String? refreshToken,
    DateTime? refreshTokenExpiresAtUtc,
    bool? isSteamLinked,
    bool? isSteamLocked,
    String? steamId,
    String? dotaRankTier,
    int? dotaLeaderboardRank,
    String? dotaPersonaName,
    String? dotaAvatarUrl,
    List<String>? roles,
    String? preferredRole,
    String? preferredLandingPage,
    bool? isRootOwner,
    String? twitchLogin,
    String? twitchChannelUrl,
    bool? isTwitchLinked,
    bool? showInTsurusLive,
  }) {
    return LoginResponse(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      token: token ?? this.token,
      expiresAtUtc: expiresAtUtc ?? this.expiresAtUtc,
      refreshToken: refreshToken ?? this.refreshToken,
      refreshTokenExpiresAtUtc:
          refreshTokenExpiresAtUtc ?? this.refreshTokenExpiresAtUtc,
      isSteamLinked: isSteamLinked ?? this.isSteamLinked,
      isSteamLocked: isSteamLocked ?? this.isSteamLocked,
      steamId: steamId ?? this.steamId,
      dotaRankTier: dotaRankTier ?? this.dotaRankTier,
      dotaLeaderboardRank: dotaLeaderboardRank ?? this.dotaLeaderboardRank,
      dotaPersonaName: dotaPersonaName ?? this.dotaPersonaName,
      dotaAvatarUrl: dotaAvatarUrl ?? this.dotaAvatarUrl,
      roles: roles ?? this.roles,
      preferredRole: preferredRole ?? this.preferredRole,
      preferredLandingPage: preferredLandingPage ?? this.preferredLandingPage,
      isRootOwner: isRootOwner ?? this.isRootOwner,
      twitchLogin: twitchLogin ?? this.twitchLogin,
      twitchChannelUrl: twitchChannelUrl ?? this.twitchChannelUrl,
      isTwitchLinked: isTwitchLinked ?? this.isTwitchLinked,
      showInTsurusLive: showInTsurusLive ?? this.showInTsurusLive,
    );
  }

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    // Suporte caso venha envelopado em 'data'
    final target = json['data'] is Map<String, dynamic>
        ? (json['data'] as Map<String, dynamic>)
        : json;

    // Suporte a AuthSessionDto aninhado ({ token, expiresAtUtc, user: { ... } })
    // com fallback para CurrentUserProfileDto plano (GET /auth/me e TokenStorage).
    final userMap = target['user'] is Map<String, dynamic>
        ? target['user'] as Map<String, dynamic>
        : (target['User'] is Map<String, dynamic>
            ? target['User'] as Map<String, dynamic>
            : target);

    final token = (target['token'] ??
            target['accessToken'] ??
            target['jwt'] ??
            target['bearerToken'] ??
            '')
        .toString();

    final expires = AppDateFormatter.tryParse(target['expiresAtUtc']);
    final rawRefreshToken =
        (target['refreshToken'] ?? target['RefreshToken'])?.toString().trim();
    final String? refreshToken =
        (rawRefreshToken != null && rawRefreshToken.isNotEmpty)
            ? rawRefreshToken
            : null;
    final refreshTokenExpiresAtUtc = AppDateFormatter.tryParse(
      target['refreshTokenExpiresAtUtc'] ?? target['RefreshTokenExpiresAtUtc'],
    );

    final rawRoles = userMap['roles'];
    List<String> parsedRoles = [];
    if (rawRoles is List) {
      parsedRoles = rawRoles.map((e) => e.toString()).toList();
    }

    final steamId =
        userMap['steamId']?.toString() ?? userMap['SteamId']?.toString();
    final rawSteamLinked = userMap['isSteamLinked'] ?? userMap['IsSteamLinked'];
    final rawSteamLocked = userMap['isSteamLocked'] ?? userMap['IsSteamLocked'];

    final bool isLinked = rawSteamLinked == true ||
        rawSteamLinked?.toString().toLowerCase() == 'true' ||
        (steamId != null && steamId.isNotEmpty);

    final bool isLocked = rawSteamLocked == true ||
        rawSteamLocked?.toString().toLowerCase() == 'true' ||
        userMap['isLocked'] == true;

    final generalPrefs =
        userMap['generalPreferences'] ?? userMap['GeneralPreferences'];
    final nestedLandingPage = generalPrefs is Map
        ? (generalPrefs['preferredLandingPage'] ??
            generalPrefs['PreferredLandingPage'])
        : null;

    final preferredLandingPage =
        userMap['preferredLandingPage']?.toString() ??
            userMap['PreferredLandingPage']?.toString() ??
            nestedLandingPage?.toString() ??
            'Player';

    final rawRootOwner = userMap['isRootOwner'] ?? userMap['IsRootOwner'];
    final bool isRootOwner = rawRootOwner == true ||
        rawRootOwner?.toString().toLowerCase() == 'true';

    final rawTwitchLogin =
        (userMap['twitchLogin'] ?? userMap['TwitchLogin'])?.toString().trim();
    final String? twitchLogin =
        (rawTwitchLogin != null && rawTwitchLogin.isNotEmpty)
            ? rawTwitchLogin
            : null;
    final rawTwitchUrl =
        (userMap['twitchChannelUrl'] ?? userMap['TwitchChannelUrl'])
            ?.toString()
            .trim();
    final String? twitchChannelUrl =
        (rawTwitchUrl != null && rawTwitchUrl.isNotEmpty)
            ? rawTwitchUrl
            : (twitchLogin != null ? 'https://www.twitch.tv/$twitchLogin' : null);
    final rawTwitchLinked =
        userMap['isTwitchLinked'] ?? userMap['IsTwitchLinked'];
    final bool isTwitchLinked = rawTwitchLinked != null
        ? (rawTwitchLinked == true ||
            rawTwitchLinked.toString().toLowerCase() == 'true')
        : twitchLogin != null;
    final rawShowInLive =
        userMap['showInTsurusLive'] ?? userMap['ShowInTsurusLive'];
    final bool showInTsurusLive = rawShowInLive == null
        ? true
        : (rawShowInLive == true ||
            rawShowInLive.toString().toLowerCase() == 'true');

    return LoginResponse(
      userId: userMap['userId']?.toString() ?? userMap['id']?.toString() ?? '',
      email: userMap['email']?.toString() ?? '',
      displayName: userMap['displayName']?.toString() ??
          userMap['userName']?.toString() ??
          userMap['email']?.toString() ??
          'Usuário',
      role: userMap['role']?.toString() ?? 'User',
      token: token,
      expiresAtUtc: expires,
      refreshToken: refreshToken,
      refreshTokenExpiresAtUtc: refreshTokenExpiresAtUtc,
      isSteamLinked: isLinked,
      isSteamLocked: isLocked,
      steamId: steamId,
      dotaRankTier: userMap['dotaRankTier']?.toString() ??
          userMap['rankTier']?.toString() ??
          userMap['RankTier']?.toString() ??
          userMap['DotaRankTier']?.toString(),
      dotaLeaderboardRank: userMap['dotaLeaderboardRank'] is int
          ? userMap['dotaLeaderboardRank'] as int
          : (userMap['leaderboardRank'] is int
              ? userMap['leaderboardRank'] as int
              : int.tryParse(userMap['dotaLeaderboardRank']?.toString() ??
                  userMap['leaderboardRank']?.toString() ??
                  userMap['LeaderboardRank']?.toString() ??
                  '')),
      dotaPersonaName: userMap['dotaPersonaName']?.toString() ??
          userMap['personaName']?.toString() ??
          userMap['PersonaName']?.toString() ??
          userMap['DotaPersonaName']?.toString(),
      dotaAvatarUrl: userMap['dotaAvatarUrl']?.toString() ??
          userMap['avatarUrl']?.toString() ??
          userMap['AvatarUrl']?.toString() ??
          userMap['DotaAvatarUrl']?.toString(),
      roles: parsedRoles,
      preferredRole: userMap['preferredRole']?.toString(),
      preferredLandingPage: preferredLandingPage,
      isRootOwner: isRootOwner,
      twitchLogin: twitchLogin,
      twitchChannelUrl: twitchChannelUrl,
      isTwitchLinked: isTwitchLinked,
      showInTsurusLive: showInTsurusLive,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'displayName': displayName,
        'role': role,
        'token': token,
        'expiresAtUtc': expiresAtUtc?.toIso8601String(),
        'refreshToken': refreshToken,
        'refreshTokenExpiresAtUtc': refreshTokenExpiresAtUtc?.toIso8601String(),
        'isSteamLinked': isSteamLinked,
        'isSteamLocked': isSteamLocked,
        'steamId': steamId,
        'dotaRankTier': dotaRankTier,
        'dotaLeaderboardRank': dotaLeaderboardRank,
        'dotaPersonaName': dotaPersonaName,
        'dotaAvatarUrl': dotaAvatarUrl,
        'roles': roles,
        'preferredRole': preferredRole,
        'preferredLandingPage': preferredLandingPage,
        'isRootOwner': isRootOwner,
        'twitchLogin': twitchLogin,
        'twitchChannelUrl': twitchChannelUrl,
        'isTwitchLinked': isTwitchLinked,
        'showInTsurusLive': showInTsurusLive,
      };
}
