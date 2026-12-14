import 'package:flutter/material.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/app_date_formatter.dart';
import 'tournament_status.dart';

/// Contrato enxuto (Context-Specific DTO) para listagem e cards de torneios (GET /api/v1/tournaments).
/// Não inclui listas pesadas como Teams[], BracketSlots[] ou DraftPlayerPool[].
class TournamentSummaryDto {
  final String id;
  final String name;
  final String? bannerUrl;
  final TournamentStatus status;
  final int teamCount;
  final int groupCount;
  final String formatType;
  final String playoffFormat;
  final String? draftSessionId;
  final String? championId;
  final String? championName;
  final DateTime createdAtUtc;
  final DateTime? startDateUtc;
  final DateTime? endDateUtc;
  final int registeredTeamCount;
  final int? registeredPlayerCount;
  final int? minRequiredPlayers;
  final bool isResultSubmissionLocked;

  const TournamentSummaryDto({
    required this.id,
    required this.name,
    this.bannerUrl,
    required this.status,
    required this.teamCount,
    this.groupCount = 0,
    required this.formatType,
    required this.playoffFormat,
    this.draftSessionId,
    this.championId,
    this.championName,
    required this.createdAtUtc,
    this.startDateUtc,
    this.endDateUtc,
    this.registeredTeamCount = 0,
    this.registeredPlayerCount,
    this.minRequiredPlayers,
    this.isResultSubmissionLocked = false,
  });

  factory TournamentSummaryDto.fromJson(Map<String, dynamic> json) {
    return TournamentSummaryDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Torneio sem nome',
      bannerUrl: json['bannerUrl']?.toString() ?? json['banner']?.toString(),
      status: TournamentStatus.fromValue(json['status']),
      teamCount: (json['teamCount'] as num?)?.toInt() ?? 8,
      groupCount: (json['groupCount'] as num?)?.toInt() ?? 0,
      formatType: json['formatType']?.toString() ?? 'DirectPlayoffs',
      playoffFormat: json['playoffFormat']?.toString() ?? 'SingleElimination',
      draftSessionId: json['draftSessionId']?.toString(),
      championId: json['championId']?.toString(),
      championName: json['championName']?.toString(),
      createdAtUtc: AppDateFormatter.tryParse(
        json['createdAtUtc'],
        fallback: DateTime.now(),
      )!,
      startDateUtc: AppDateFormatter.tryParse(json['startDateUtc']),
      endDateUtc: AppDateFormatter.tryParse(json['endDateUtc']),
      registeredTeamCount: (json['registeredTeamCount'] as num?)?.toInt() ?? 0,
      registeredPlayerCount: (json['registeredPlayerCount'] as num?)?.toInt(),
      minRequiredPlayers: (json['minRequiredPlayers'] as num?)?.toInt(),
      isResultSubmissionLocked:
          json['isResultSubmissionLocked'] as bool? ?? false,
    );
  }

  // --- Getters Visuais para Cards e Listagens (Dumb UI) ---

  String? get resolvedBannerUrl => ApiEndpoints.resolveMediaUrl(bannerUrl);

  bool get hasBanner =>
      resolvedBannerUrl != null && resolvedBannerUrl!.isNotEmpty;

  bool get isRegistrationOpen => status == TournamentStatus.registrationOpen;

  bool get isRegistrationClosed =>
      status != TournamentStatus.registrationOpen &&
      status != TournamentStatus.draft;

  String get registrationStatusLabel {
    if (status == TournamentStatus.draft) return 'Rascunho';
    return isRegistrationOpen ? 'Inscrições Abertas' : 'Inscrições Fechadas';
  }

  bool get isFull => registeredTeamCount >= teamCount;

  bool get hasDraftSession =>
      draftSessionId != null && draftSessionId!.isNotEmpty;

  int get effectiveMinRequiredPlayers => minRequiredPlayers ?? 0;

  int get availableSlots =>
      (teamCount - registeredTeamCount).clamp(0, teamCount);

  double get occupancyProgress {
    if (hasDraftSession) {
      final count = registeredPlayerCount ?? 0;
      final minPlayers = effectiveMinRequiredPlayers;
      return minPlayers > 0 ? (count / minPlayers).clamp(0.0, 1.0) : 0.0;
    }
    return teamCount > 0
        ? (registeredTeamCount / teamCount).clamp(0.0, 1.0)
        : 0.0;
  }

  String get teamsProgressLabel {
    if (hasDraftSession) {
      final count = registeredPlayerCount ?? 0;
      return '$count / $effectiveMinRequiredPlayers jogadores';
    }
    return '$registeredTeamCount / $teamCount times';
  }

  String get slotsSummaryLabel {
    if (hasDraftSession) {
      return '$teamCount times';
    }
    return isFull
        ? '$teamCount times'
        : '$availableSlots ${availableSlots == 1 ? "vaga disponível" : "vagas disponíveis"}';
  }

  String get formatLabel {
    switch (formatType) {
      case 'DirectPlayoffs':
        return 'Mata-Mata Direto';
      case 'GroupStageAndPlayoffs':
        return 'Grupos + Playoffs';
      case 'GroupStageDirectFinal':
        return 'Grupos + Final Direta';
      default:
        return formatType;
    }
  }

  String get playoffFormatLabel {
    switch (playoffFormat) {
      case 'SingleElimination':
        return 'Eliminatória Simples';
      case 'DoubleElimination':
        return 'Eliminatória Dupla';
      default:
        return playoffFormat;
    }
  }

  String get entryModeLabel =>
      hasDraftSession ? 'Draft de Jogadores' : 'Times Fechados';

  IconData get entryModeIcon =>
      hasDraftSession ? Icons.shuffle_rounded : Icons.shield_rounded;

  Color get entryModeColor =>
      hasDraftSession ? AppColors.primaryNeon : AppColors.dotaGoldLight;

  String get bannerPrimaryStatusLabel => status.label;

  Color get bannerPrimaryStatusColor => status.color;

  bool get hasChampion =>
      championName != null && championName!.trim().isNotEmpty;

  String get periodSummaryLabel {
    if (startDateUtc != null && endDateUtc != null) {
      return 'Início: ${AppDateFormatter.formatDate(startDateUtc)} • Término: ${AppDateFormatter.formatDate(endDateUtc)}';
    }
    if (startDateUtc != null) {
      return 'Início: ${AppDateFormatter.formatDate(startDateUtc)} • Término: Ainda não definido';
    }
    return 'Criado em ${AppDateFormatter.formatDate(createdAtUtc)}';
  }

  String get actionCtaLabel =>
      isRegistrationOpen ? 'ACESSAR INSCRIÇÃO' : 'VER CAMPEONATO';
}
