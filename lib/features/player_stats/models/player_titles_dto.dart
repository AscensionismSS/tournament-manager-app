import '../../../../core/utils/app_date_formatter.dart';

/// DTO raiz de GET /api/v1/players/{id}/titles.
class PlayerTitlesDto {
  final int totalTitles;
  final int runnerUpCount;
  final int top3Count;
  final List<PlayerTitleEntryDto> titles;
  final List<PlayerTournamentHistoryItemDto> tournamentsHistory;

  const PlayerTitlesDto({
    this.totalTitles = 0,
    this.runnerUpCount = 0,
    this.top3Count = 0,
    this.titles = const [],
    this.tournamentsHistory = const [],
  });

  factory PlayerTitlesDto.fromJson(Map<String, dynamic> json) {
    return PlayerTitlesDto(
      totalTitles: (json['totalTitles'] as num?)?.toInt() ?? 0,
      runnerUpCount: (json['runnerUpCount'] as num?)?.toInt() ?? 0,
      top3Count: (json['top3Count'] as num?)?.toInt() ?? 0,
      titles: (json['titles'] as List<dynamic>?)
              ?.map((e) => PlayerTitleEntryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      tournamentsHistory: (json['tournamentsHistory'] as List<dynamic>?)
              ?.map((e) =>
                  PlayerTournamentHistoryItemDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

/// Card de título conquistado (PlayerTitleEntryDto).
class PlayerTitleEntryDto {
  final String tournamentId;
  final String tournamentName;
  final String? bannerUrl;
  final String teamId;
  final String teamName;
  final String roleInTeam;
  final DateTime? awardedAtUtc;

  const PlayerTitleEntryDto({
    required this.tournamentId,
    required this.tournamentName,
    this.bannerUrl,
    required this.teamId,
    required this.teamName,
    required this.roleInTeam,
    this.awardedAtUtc,
  });

  factory PlayerTitleEntryDto.fromJson(Map<String, dynamic> json) {
    return PlayerTitleEntryDto(
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? '',
      bannerUrl: json['bannerUrl']?.toString(),
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      roleInTeam: json['roleInTeam']?.toString() ?? 'Titular',
      awardedAtUtc: AppDateFormatter.tryParse(json['awardedAtUtc']),
    );
  }

  String get formattedAwardedAt => AppDateFormatter.formatDate(awardedAtUtc);
}

/// Histórico de participação em torneio (PlayerTournamentHistoryItemDto).
class PlayerTournamentHistoryItemDto {
  final String tournamentId;
  final String tournamentName;
  final String? bannerUrl;
  final String status;
  final String teamId;
  final String teamName;
  final String roleInTeam;
  final String placement;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final double avgKda;
  final DateTime? createdAtUtc;

  const PlayerTournamentHistoryItemDto({
    required this.tournamentId,
    required this.tournamentName,
    this.bannerUrl,
    required this.status,
    required this.teamId,
    required this.teamName,
    required this.roleInTeam,
    required this.placement,
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.avgKda = 0,
    this.createdAtUtc,
  });

  factory PlayerTournamentHistoryItemDto.fromJson(Map<String, dynamic> json) {
    return PlayerTournamentHistoryItemDto(
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? '',
      bannerUrl: json['bannerUrl']?.toString(),
      status: json['status']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      roleInTeam: json['roleInTeam']?.toString() ?? '',
      placement: json['placement']?.toString() ?? 'Participant',
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      avgKda: (json['avgKda'] as num?)?.toDouble() ?? 0.0,
      createdAtUtc: AppDateFormatter.tryParse(json['createdAtUtc']),
    );
  }

  String get placementLabel {
    switch (placement.toLowerCase()) {
      case 'champion':
        return 'Campeão';
      case 'runnerup':
        return 'Vice-Campeão';
      case 'top3':
        return 'Top 3';
      default:
        return 'Participante';
    }
  }

  bool get isChampion => placement.toLowerCase() == 'champion';
  bool get isRunnerUp => placement.toLowerCase() == 'runnerup';
  bool get isTop3 => placement.toLowerCase() == 'top3';

  String get formattedRecord => '${wins}V - ${losses}D';
  String get formattedKda => avgKda.toStringAsFixed(2);
  String get formattedDate => AppDateFormatter.formatDate(createdAtUtc);
}
