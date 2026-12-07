import '../../../../core/utils/dota_hero_helper.dart';
import 'player_profile_summary_dto.dart';

/// DTO raiz de GET /api/v1/players/{nick}/stats.
class PlayerStatsDto {
  final PlayerProfileSummaryDto profile;
  final String? filteredTournamentId;
  final PlayerOverviewSummaryDto summary;
  final List<PlayerHeroPoolItemDto> heroPool;
  final PlayerPersonalRecordsDto personalRecords;
  final List<PlayerTournamentOptionDto> availableTournaments;

  const PlayerStatsDto({
    required this.profile,
    this.filteredTournamentId,
    required this.summary,
    this.heroPool = const [],
    required this.personalRecords,
    this.availableTournaments = const [],
  });

  factory PlayerStatsDto.fromJson(Map<String, dynamic> json) {
    return PlayerStatsDto(
      profile: PlayerProfileSummaryDto.fromJson(
        (json['profile'] as Map<String, dynamic>?) ?? const {},
      ),
      filteredTournamentId: json['filteredTournamentId']?.toString(),
      summary: PlayerOverviewSummaryDto.fromJson(
        (json['summary'] as Map<String, dynamic>?) ?? const {},
      ),
      heroPool: (json['heroPool'] as List<dynamic>?)
              ?.map((e) => PlayerHeroPoolItemDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      personalRecords: PlayerPersonalRecordsDto.fromJson(
        (json['personalRecords'] as Map<String, dynamic>?) ?? const {},
      ),
      availableTournaments: (json['availableTournaments'] as List<dynamic>?)
              ?.map((e) => PlayerTournamentOptionDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

/// Resumo de KPIs gerais do jogador (PlayerOverviewSummaryDto).
class PlayerOverviewSummaryDto {
  final int totalGames;
  final int wins;
  final int losses;
  final double winRate;
  final double avgKda;
  final int tournamentsPlayed;
  final int titlesWon;

  const PlayerOverviewSummaryDto({
    this.totalGames = 0,
    this.wins = 0,
    this.losses = 0,
    this.winRate = 0,
    this.avgKda = 0,
    this.tournamentsPlayed = 0,
    this.titlesWon = 0,
  });

  factory PlayerOverviewSummaryDto.fromJson(Map<String, dynamic> json) {
    return PlayerOverviewSummaryDto(
      totalGames: (json['totalGames'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toDouble() ?? 0.0,
      avgKda: (json['avgKda'] as num?)?.toDouble() ?? 0.0,
      tournamentsPlayed: (json['tournamentsPlayed'] as num?)?.toInt() ?? 0,
      titlesWon: (json['titlesWon'] as num?)?.toInt() ?? 0,
    );
  }

  String get formattedWinRate => '${winRate.toStringAsFixed(1)}%';
  String get formattedRecord => '${wins}V - ${losses}D';
  String get formattedKda => avgKda.toStringAsFixed(2);
}

/// Item da Hero Pool do jogador (PlayerHeroPoolItemDto).
class PlayerHeroPoolItemDto {
  final int heroId;
  final String? heroName;
  final int games;
  final int wins;
  final int losses;
  final double winRate;
  final double avgKills;
  final double avgDeaths;
  final double avgAssists;
  final double avgKda;
  final double avgGpm;
  final double avgXpm;
  final double avgHeroDamage;

  const PlayerHeroPoolItemDto({
    required this.heroId,
    this.heroName,
    this.games = 0,
    this.wins = 0,
    this.losses = 0,
    this.winRate = 0,
    this.avgKills = 0,
    this.avgDeaths = 0,
    this.avgAssists = 0,
    this.avgKda = 0,
    this.avgGpm = 0,
    this.avgXpm = 0,
    this.avgHeroDamage = 0,
  });

  factory PlayerHeroPoolItemDto.fromJson(Map<String, dynamic> json) {
    return PlayerHeroPoolItemDto(
      heroId: (json['heroId'] as num?)?.toInt() ?? 0,
      heroName: json['heroName']?.toString(),
      games: (json['games'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toDouble() ?? 0.0,
      avgKills: (json['avgKills'] as num?)?.toDouble() ?? 0.0,
      avgDeaths: (json['avgDeaths'] as num?)?.toDouble() ?? 0.0,
      avgAssists: (json['avgAssists'] as num?)?.toDouble() ?? 0.0,
      avgKda: (json['avgKda'] as num?)?.toDouble() ?? 0.0,
      avgGpm: (json['avgGpm'] as num?)?.toDouble() ?? 0.0,
      avgXpm: (json['avgXpm'] as num?)?.toDouble() ?? 0.0,
      avgHeroDamage: (json['avgHeroDamage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get displayName =>
      DotaHeroHelper.getDisplayName(heroId: heroId, rawName: heroName);

  String? get iconAsset =>
      DotaHeroHelper.resolveHeroAsset(heroId: heroId, rawName: heroName);

  String? get horizontalAsset => DotaHeroHelper.resolveHeroAsset(
        heroId: heroId,
        rawName: heroName,
        type: DotaHeroImageType.horizontal,
      );

  String get formattedRecord => '${wins}V - ${losses}D';
  String get formattedWinRate => '${winRate.toStringAsFixed(0)}%';
  String get formattedKda => avgKda.toStringAsFixed(2);
  String get formattedGpmXpm => '${avgGpm.round()} / ${avgXpm.round()}';
}

/// Recordes pessoais do jogador (PlayerPersonalRecordsDto).
class PlayerPersonalRecordsDto {
  final PlayerRecordEntryDto? mostKills;
  final PlayerRecordEntryDto? mostAssists;
  final PlayerRecordEntryDto? highestGpm;
  final PlayerRecordEntryDto? highestXpm;
  final PlayerRecordEntryDto? highestHeroDamage;
  final PlayerRecordEntryDto? highestTowerDamage;
  final PlayerRecordEntryDto? highestHeroHealing;
  final PlayerRecordEntryDto? mostWardsPlaced;

  const PlayerPersonalRecordsDto({
    this.mostKills,
    this.mostAssists,
    this.highestGpm,
    this.highestXpm,
    this.highestHeroDamage,
    this.highestTowerDamage,
    this.highestHeroHealing,
    this.mostWardsPlaced,
  });

  factory PlayerPersonalRecordsDto.fromJson(Map<String, dynamic> json) {
    PlayerRecordEntryDto? parseEntry(String key) {
      final raw = json[key];
      if (raw is Map<String, dynamic>) {
        return PlayerRecordEntryDto.fromJson(raw);
      }
      return null;
    }

    return PlayerPersonalRecordsDto(
      mostKills: parseEntry('mostKills'),
      mostAssists: parseEntry('mostAssists'),
      highestGpm: parseEntry('highestGpm'),
      highestXpm: parseEntry('highestXpm'),
      highestHeroDamage: parseEntry('highestHeroDamage'),
      highestTowerDamage: parseEntry('highestTowerDamage'),
      highestHeroHealing: parseEntry('highestHeroHealing'),
      mostWardsPlaced: parseEntry('mostWardsPlaced'),
    );
  }

  List<({String label, PlayerRecordEntryDto entry, bool isDuration})>
      get nonNullRecords {
    final items = <({String label, PlayerRecordEntryDto entry, bool isDuration})>[];
    for (final slot in allRecordSlots) {
      if (slot.entry != null) {
        items.add((
          label: slot.label,
          entry: slot.entry!,
          isDuration: slot.isDuration,
        ));
      }
    }
    return items;
  }

  /// Lista fixa com os 8 recordes possíveis (4 linhas de 2 colunas, sem item órfão).
  List<({String label, PlayerRecordEntryDto? entry, bool isDuration})>
      get allRecordSlots => [
        (label: 'Abates', entry: mostKills, isDuration: false),
        (label: 'Assistências', entry: mostAssists, isDuration: false),
        (label: 'GPM', entry: highestGpm, isDuration: false),
        (label: 'XPM', entry: highestXpm, isDuration: false),
        (label: 'Dano em Heróis', entry: highestHeroDamage, isDuration: false),
        (label: 'Dano em Torres', entry: highestTowerDamage, isDuration: false),
        (label: 'Cura', entry: highestHeroHealing, isDuration: false),
        (label: 'Wards Colocadas', entry: mostWardsPlaced, isDuration: false),
      ];
}

/// Entrada individual de recorde pessoal (PlayerRecordEntryDto).
class PlayerRecordEntryDto {
  final int value;
  final int heroId;
  final String? heroName;
  final String tournamentId;
  final String tournamentName;
  final String matchSeriesId;
  final int gameNumber;
  final int durationSeconds;
  final int? kills;
  final int? deaths;
  final int? assists;

  const PlayerRecordEntryDto({
    required this.value,
    required this.heroId,
    this.heroName,
    required this.tournamentId,
    required this.tournamentName,
    required this.matchSeriesId,
    required this.gameNumber,
    required this.durationSeconds,
    this.kills,
    this.deaths,
    this.assists,
  });

  factory PlayerRecordEntryDto.fromJson(Map<String, dynamic> json) {
    return PlayerRecordEntryDto(
      value: (json['value'] as num?)?.toInt() ?? 0,
      heroId: (json['heroId'] as num?)?.toInt() ?? 0,
      heroName: json['heroName']?.toString(),
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? '',
      matchSeriesId: json['matchSeriesId']?.toString() ?? '',
      gameNumber: (json['gameNumber'] as num?)?.toInt() ?? 1,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      kills: (json['kills'] as num?)?.toInt(),
      deaths: (json['deaths'] as num?)?.toInt(),
      assists: (json['assists'] as num?)?.toInt(),
    );
  }

  String get heroDisplayName =>
      DotaHeroHelper.getDisplayName(heroId: heroId, rawName: heroName);

  String? get heroAsset =>
      DotaHeroHelper.resolveHeroAsset(heroId: heroId, rawName: heroName);

  String? get heroHorizontalAsset => DotaHeroHelper.resolveHeroAsset(
        heroId: heroId,
        rawName: heroName,
        type: DotaHeroImageType.horizontal,
      );

  String? get formattedKda {
    if (kills == null || deaths == null || assists == null) return null;
    return '$kills/$deaths/$assists';
  }

  String get formattedDuration {
    final min = value ~/ 60;
    final sec = value % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}
