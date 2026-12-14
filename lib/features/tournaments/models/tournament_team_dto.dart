import '../../draft/models/draft_player_dto.dart';
import '../../draft/models/draft_team_dto.dart';

/// DTO de equipe inscrita em um torneio (Tournaments.Contracts/Tournaments/TournamentTeamDto).
class TournamentTeamDto {
  final String id;
  final String name;
  final String? captainId;
  final List<DraftPlayerDto> starters;
  final List<DraftPlayerDto> reserves;

  const TournamentTeamDto({
    required this.id,
    required this.name,
    this.captainId,
    this.starters = const [],
    this.reserves = const [],
  });

  factory TournamentTeamDto.fromJson(Map<String, dynamic> json) {
    final rawCaptainId = json['captainId']?.toString().trim();
    return TournamentTeamDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Equipe',
      captainId:
          rawCaptainId != null && rawCaptainId.isNotEmpty ? rawCaptainId : null,
      starters: (json['starters'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(DraftPlayerDto.fromJson)
              .toList() ??
          const [],
      reserves: (json['reserves'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(DraftPlayerDto.fromJson)
              .toList() ??
          const [],
    );
  }

  bool get hasRoster =>
      (captainId != null && captainId!.trim().isNotEmpty) ||
      starters.isNotEmpty ||
      reserves.isNotEmpty;

  DraftTeamDto toDraftTeamDto({int pickOrder = 0}) {
    return DraftTeamDto(
      id: id,
      name: name,
      captainId: captainId,
      pickOrder: pickOrder,
      starters: starters,
      reserves: reserves,
    );
  }
}
