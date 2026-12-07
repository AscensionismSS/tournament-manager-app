import '../../../../core/utils/dota_hero_helper.dart';

/// DTO raiz de GET /api/v1/players/{nick}/matches.
class PlayerMatchesPageDto {
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final List<PlayerMatchHistoryItemDto> items;

  const PlayerMatchesPageDto({
    this.page = 1,
    this.pageSize = 15,
    this.totalCount = 0,
    this.totalPages = 0,
    this.items = const [],
  });

  factory PlayerMatchesPageDto.fromJson(Map<String, dynamic> json) {
    return PlayerMatchesPageDto(
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 15,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) =>
                  PlayerMatchHistoryItemDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

/// Item individual do histórico de partidas (PlayerMatchHistoryItemDto).
class PlayerMatchHistoryItemDto {
  final String matchSeriesId;
  final String tournamentId;
  final String tournamentName;
  final String? tournamentBannerUrl;
  final int gameNumber;
  final int? dotaMatchId;
  final String teamId;
  final String teamName;
  final bool isWin;
  final String resultSource;
  final bool isWalkover;
  final int durationSeconds;
  final int? heroId;
  final String? heroName;
  final int? kills;
  final int? deaths;
  final int? assists;

  const PlayerMatchHistoryItemDto({
    required this.matchSeriesId,
    required this.tournamentId,
    required this.tournamentName,
    this.tournamentBannerUrl,
    required this.gameNumber,
    this.dotaMatchId,
    required this.teamId,
    required this.teamName,
    this.isWin = false,
    this.resultSource = 'Manual',
    this.isWalkover = false,
    this.durationSeconds = 0,
    this.heroId,
    this.heroName,
    this.kills,
    this.deaths,
    this.assists,
  });

  factory PlayerMatchHistoryItemDto.fromJson(Map<String, dynamic> json) {
    return PlayerMatchHistoryItemDto(
      matchSeriesId: json['matchSeriesId']?.toString() ?? '',
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? '',
      tournamentBannerUrl: json['tournamentBannerUrl']?.toString(),
      gameNumber: (json['gameNumber'] as num?)?.toInt() ?? 1,
      dotaMatchId: (json['dotaMatchId'] as num?)?.toInt(),
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      isWin: json['isWin'] as bool? ?? false,
      resultSource: json['resultSource']?.toString() ?? 'Manual',
      isWalkover: json['isWalkover'] as bool? ?? false,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      heroId: (json['heroId'] as num?)?.toInt(),
      heroName: json['heroName']?.toString(),
      kills: (json['kills'] as num?)?.toInt(),
      deaths: (json['deaths'] as num?)?.toInt(),
      assists: (json['assists'] as num?)?.toInt(),
    );
  }

  bool get isManualOnly => isWalkover || resultSource.toLowerCase() == 'manual';

  String get sourceBadgeLabel => isWalkover ? 'W.O.' : 'Manual';

  String get resultLabel => isWin ? 'Vitória' : 'Derrota';

  String get resultLetter => isWin ? 'V' : 'D';

  String get heroDisplayName => (heroId != null && heroId! > 0)
      ? DotaHeroHelper.getDisplayName(heroId: heroId!, rawName: heroName)
      : (isWalkover ? 'Vitória/Derrota por W.O.' : 'Resultado Manual');

  String? get heroAsset => (heroId != null && heroId! > 0)
      ? DotaHeroHelper.resolveHeroAsset(
          heroId: heroId!,
          rawName: heroName,
          type: DotaHeroImageType.horizontal,
        )
      : null;

  String get formattedDuration {
    if (isWalkover) return 'W.O.';
    if (durationSeconds <= 0) return '--:--';
    final min = durationSeconds ~/ 60;
    final sec = durationSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  String get formattedKda {
    if (kills == null || deaths == null || assists == null) return '-';
    return '$kills / $deaths / $assists';
  }
}
