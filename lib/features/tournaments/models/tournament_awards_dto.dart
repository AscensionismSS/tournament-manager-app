import '../../../core/utils/app_date_formatter.dart';
import '../../../core/utils/dota_hero_helper.dart';

/// DTO raiz de GET /api/v1/tournaments/{id}/awards (Tournaments.Contracts/Tournaments/TournamentAwardsDtos.cs).
class TournamentAwardsDto {
  final String tournamentId;
  final String tournamentName;
  final String? bannerUrl;
  final String status;
  final DateTime? completedAtUtc;
  final List<TournamentPodiumEntryDto> podium;
  final List<TournamentEditionAwardDto> editionRecords;

  const TournamentAwardsDto({
    required this.tournamentId,
    required this.tournamentName,
    this.bannerUrl,
    required this.status,
    this.completedAtUtc,
    this.podium = const [],
    this.editionRecords = const [],
  });

  factory TournamentAwardsDto.fromJson(Map<String, dynamic> json) {
    return TournamentAwardsDto(
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? '',
      bannerUrl: json['bannerUrl']?.toString(),
      status: json['status']?.toString() ?? '',
      completedAtUtc: AppDateFormatter.tryParse(json['completedAtUtc']),
      podium: (json['podium'] as List<dynamic>?)
              ?.map((e) =>
                  TournamentPodiumEntryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      editionRecords: (json['editionRecords'] as List<dynamic>?)
              ?.map((e) => TournamentEditionAwardDto.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  String get formattedCompletedAt =>
      AppDateFormatter.formatDate(completedAtUtc);
}

/// Entrada de pódio (1º, 2º ou 3º lugar) com elenco completo.
class TournamentPodiumEntryDto {
  final String placement;
  final int rank;
  final String teamId;
  final String teamName;
  final List<TournamentPodiumPlayerDto> players;

  const TournamentPodiumEntryDto({
    required this.placement,
    required this.rank,
    required this.teamId,
    required this.teamName,
    this.players = const [],
  });

  factory TournamentPodiumEntryDto.fromJson(Map<String, dynamic> json) {
    return TournamentPodiumEntryDto(
      placement: json['placement']?.toString() ?? '',
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      players: (json['players'] as List<dynamic>?)
              ?.map((e) => TournamentPodiumPlayerDto.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  String get placementLabel {
    switch (placement.toLowerCase()) {
      case 'champion':
        return '1º Lugar • Campeão';
      case 'runnerup':
        return '2º Lugar • Vice-Campeão';
      case 'top3':
        return '3º Lugar • Top 3';
      default:
        return rank > 0 ? '$rankº Lugar' : placement;
    }
  }

  bool get isChampion => placement.toLowerCase() == 'champion' || rank == 1;
  bool get isRunnerUp => placement.toLowerCase() == 'runnerup' || rank == 2;
  bool get isThirdPlace => placement.toLowerCase() == 'top3' || rank == 3;
  bool get isFourthPlace => placement.toLowerCase() == 'top4' || rank == 4;
}

/// Jogador integrante de um time no pódio.
class TournamentPodiumPlayerDto {
  final String playerId;
  final String name;
  final String roleInTeam;
  final String? avatarUrl;

  const TournamentPodiumPlayerDto({
    required this.playerId,
    required this.name,
    required this.roleInTeam,
    this.avatarUrl,
  });

  factory TournamentPodiumPlayerDto.fromJson(Map<String, dynamic> json) {
    return TournamentPodiumPlayerDto(
      playerId: json['playerId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Jogador',
      roleInTeam: json['roleInTeam']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
    );
  }

  bool get isCaptain => roleInTeam.trim().toLowerCase() == 'captain';
  bool get isReserve => roleInTeam.trim().toLowerCase() == 'reserve';

  String get roleLabel {
    switch (roleInTeam.trim().toLowerCase()) {
      case 'captain':
        return 'Capitão';
      case 'starter':
        return 'Titular';
      case 'reserve':
        return 'Reserva';
      default:
        return roleInTeam.trim().isEmpty ? 'Titular' : roleInTeam;
    }
  }
}

/// Recorde individual da edição (Melhores da Edição).
class TournamentEditionAwardDto {
  final String awardCode;
  final String category;
  final String title;
  final String description;
  final String teamId;
  final String teamName;
  final String playerId;
  final String playerName;
  final double value;
  final String displayValue;
  final int heroId;
  final String? heroName;
  final String matchSeriesId;
  final int gameNumber;
  final DateTime? awardedAtUtc;

  const TournamentEditionAwardDto({
    required this.awardCode,
    required this.category,
    required this.title,
    required this.description,
    required this.teamId,
    required this.teamName,
    required this.playerId,
    required this.playerName,
    required this.value,
    required this.displayValue,
    required this.heroId,
    this.heroName,
    required this.matchSeriesId,
    required this.gameNumber,
    this.awardedAtUtc,
  });

  factory TournamentEditionAwardDto.fromJson(Map<String, dynamic> json) {
    return TournamentEditionAwardDto(
      awardCode: json['awardCode']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? '',
      playerName: json['playerName']?.toString() ?? 'Jogador',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      displayValue: json['displayValue']?.toString() ?? '',
      heroId: (json['heroId'] as num?)?.toInt() ?? 0,
      heroName: json['heroName']?.toString(),
      matchSeriesId: json['matchSeriesId']?.toString() ?? '',
      gameNumber: (json['gameNumber'] as num?)?.toInt() ?? 0,
      awardedAtUtc: AppDateFormatter.tryParse(json['awardedAtUtc']),
    );
  }

  String get resolvedHeroName =>
      DotaHeroHelper.getDisplayName(heroId: heroId, rawName: heroName);

  String? get heroHorizontalAsset => DotaHeroHelper.resolveHeroAsset(
        heroId: heroId,
        rawName: heroName,
        type: DotaHeroImageType.horizontal,
      );
}
