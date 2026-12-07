import '../../../../core/utils/tournament_input_rules.dart';

/// Contrato enxuto (Context-Specific DTO) para exibição de mapas na listagem de partidas do torneio.
/// Envia apenas os HeroIds de cada equipe em vez do payload completo de PlayerStats.
class MatchGameSummaryDto {
  final String id;
  final int gameNumber;
  final String resultSource;
  final String winnerTeamId;
  final int durationSeconds;
  final int teamAKills;
  final int teamBKills;
  final bool isWalkover;
  final int? dotaMatchId;
  final String? firstPickTeamId;
  final List<int> teamABanHeroIds;
  final List<int> teamBBanHeroIds;
  final List<int> teamAHeroIds;
  final List<int> teamBHeroIds;
  final int teamARoshanKills;
  final int teamBRoshanKills;
  final int teamAAegisStolen;
  final int teamBAegisStolen;

  const MatchGameSummaryDto({
    required this.id,
    required this.gameNumber,
    required this.resultSource,
    required this.winnerTeamId,
    this.durationSeconds = 0,
    this.teamAKills = 0,
    this.teamBKills = 0,
    this.isWalkover = false,
    this.dotaMatchId,
    this.firstPickTeamId,
    this.teamABanHeroIds = const [],
    this.teamBBanHeroIds = const [],
    this.teamAHeroIds = const [],
    this.teamBHeroIds = const [],
    this.teamARoshanKills = 0,
    this.teamBRoshanKills = 0,
    this.teamAAegisStolen = 0,
    this.teamBAegisStolen = 0,
  });

  factory MatchGameSummaryDto.fromJson(Map<String, dynamic> json) {
    return MatchGameSummaryDto(
      id: json['id']?.toString() ?? '',
      gameNumber: json['gameNumber'] as int? ?? 1,
      resultSource: json['resultSource']?.toString() ?? 'Manual',
      winnerTeamId: json['winnerTeamId']?.toString() ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      teamAKills: (json['teamAKills'] as num?)?.toInt() ?? 0,
      teamBKills: (json['teamBKills'] as num?)?.toInt() ?? 0,
      isWalkover: json['isWalkover'] as bool? ?? false,
      dotaMatchId: (json['dotaMatchId'] as num?)?.toInt(),
      firstPickTeamId:
          (json['firstPickTeamId'] ?? json['FirstPickTeamId'])?.toString(),
      teamABanHeroIds: (json['teamABanHeroIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      teamBBanHeroIds: (json['teamBBanHeroIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      teamAHeroIds: (json['teamAHeroIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      teamBHeroIds: (json['teamBHeroIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      teamARoshanKills:
          ((json['teamARoshanKills'] ?? json['team_a_roshan_kills']) as num?)
                  ?.toInt() ??
              0,
      teamBRoshanKills:
          ((json['teamBRoshanKills'] ?? json['team_b_roshan_kills']) as num?)
                  ?.toInt() ??
              0,
      teamAAegisStolen:
          ((json['teamAAegisStolen'] ?? json['team_a_aegis_stolen']) as num?)
                  ?.toInt() ??
              0,
      teamBAegisStolen:
          ((json['teamBAegisStolen'] ?? json['team_b_aegis_stolen']) as num?)
                  ?.toInt() ??
              0,
    );
  }

  bool get isManual => resultSource.toLowerCase() == 'manual';

  bool get isReplay => resultSource.toLowerCase() == 'replayparser';

  /// Determina se o Time A teve o First Pick no confronto (sem fallback pré-definido).
  bool isTeamAFirstPick(String? teamAId) {
    if (firstPickTeamId != null &&
        firstPickTeamId!.isNotEmpty &&
        teamAId != null) {
      return firstPickTeamId == teamAId;
    }
    return false;
  }

  /// Determina se o Time B teve o First Pick no confronto (sem fallback pré-definido).
  bool isTeamBFirstPick(String? teamBId) {
    if (firstPickTeamId != null &&
        firstPickTeamId!.isNotEmpty &&
        teamBId != null) {
      return firstPickTeamId == teamBId;
    }
    return false;
  }

  /// Duração formatada em MM:SS ou H:MM:SS
  String get formattedDuration {
    if (isWalkover) return 'W.O.';
    return TournamentInputRules.formatGameDuration(durationSeconds);
  }
}
