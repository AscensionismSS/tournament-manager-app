import '../../../../core/utils/app_date_formatter.dart';
import '../../../../core/utils/tournament_input_rules.dart';

/// DTO de submissão de replay enviada por capitão para aprovação do Admin (`PendingReplaySubmissionDto.cs`).
class PendingReplaySubmissionDto {
  final String id;
  final String tournamentId;
  final String tournamentName;
  final String matchSeriesId;
  final String slotCode;
  final String? teamAName;
  final String? teamBName;
  final int gameNumber;
  final int dotaMatchId;
  final String winnerTeamId;
  final String winnerTeamName;
  final int durationSeconds;
  final int teamAKills;
  final int teamBKills;
  final String submittedByUserId;
  final DateTime submittedAtUtc;
  final String status;
  final String? reviewedByUserId;
  final DateTime? reviewedAtUtc;
  final String? rejectionReason;

  const PendingReplaySubmissionDto({
    required this.id,
    required this.tournamentId,
    required this.tournamentName,
    required this.matchSeriesId,
    required this.slotCode,
    this.teamAName,
    this.teamBName,
    required this.gameNumber,
    required this.dotaMatchId,
    required this.winnerTeamId,
    required this.winnerTeamName,
    required this.durationSeconds,
    required this.teamAKills,
    required this.teamBKills,
    required this.submittedByUserId,
    required this.submittedAtUtc,
    required this.status,
    this.reviewedByUserId,
    this.reviewedAtUtc,
    this.rejectionReason,
  });

  factory PendingReplaySubmissionDto.fromJson(Map<String, dynamic> json) {
    final rawTeamA = json['teamAName']?.toString().trim();
    final rawTeamB = json['teamBName']?.toString().trim();
    final rawReviewedBy = json['reviewedByUserId']?.toString().trim();
    final rawRejection = json['rejectionReason']?.toString().trim();

    return PendingReplaySubmissionDto(
      id: json['id']?.toString() ?? '',
      tournamentId: json['tournamentId']?.toString() ?? '',
      tournamentName: json['tournamentName']?.toString() ?? 'Torneio',
      matchSeriesId: json['matchSeriesId']?.toString() ?? '',
      slotCode: json['slotCode']?.toString() ?? '',
      teamAName: rawTeamA != null && rawTeamA.isNotEmpty ? rawTeamA : null,
      teamBName: rawTeamB != null && rawTeamB.isNotEmpty ? rawTeamB : null,
      gameNumber: (json['gameNumber'] as num?)?.toInt() ?? 1,
      dotaMatchId: (json['dotaMatchId'] as num?)?.toInt() ?? 0,
      winnerTeamId: json['winnerTeamId']?.toString() ?? '',
      winnerTeamName: json['winnerTeamName']?.toString() ?? 'Vencedor',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      teamAKills: (json['teamAKills'] as num?)?.toInt() ?? 0,
      teamBKills: (json['teamBKills'] as num?)?.toInt() ?? 0,
      submittedByUserId: json['submittedByUserId']?.toString() ?? '',
      submittedAtUtc: AppDateFormatter.tryParse(json['submittedAtUtc']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      status: json['status']?.toString() ?? 'Pending',
      reviewedByUserId:
          rawReviewedBy != null && rawReviewedBy.isNotEmpty ? rawReviewedBy : null,
      reviewedAtUtc: AppDateFormatter.tryParse(json['reviewedAtUtc']),
      rejectionReason:
          rawRejection != null && rawRejection.isNotEmpty ? rawRejection : null,
    );
  }

  bool get isPending => status.trim().toLowerCase() == 'pending';
  bool get isApproved => status.trim().toLowerCase() == 'approved';
  bool get isRejected => status.trim().toLowerCase() == 'rejected';

  String get statusLabel {
    if (isApproved) return 'APROVADO';
    if (isRejected) return 'RECUSADO';
    return 'PENDENTE';
  }

  String get displayTeamA => teamAName ?? 'Time A';
  String get displayTeamB => teamBName ?? 'Time B';
  String get matchupLabel => '$displayTeamA vs $displayTeamB';
  String get killsScoreLabel => '$teamAKills x $teamBKills';
  String get gameLabel => 'Game #$gameNumber';
  String get dotaMatchLabel => dotaMatchId > 0 ? '#$dotaMatchId' : '-';

  String get formattedDuration =>
      TournamentInputRules.formatGameDuration(durationSeconds);

  String get formattedSubmittedAt =>
      AppDateFormatter.formatDateTime(submittedAtUtc);

  String get formattedReviewedAt =>
      AppDateFormatter.formatDateTime(reviewedAtUtc);

  bool get hasRejectionReason =>
      rejectionReason != null && rejectionReason!.trim().isNotEmpty;

  String get searchableText => [
        tournamentName,
        slotCode,
        displayTeamA,
        displayTeamB,
        winnerTeamName,
        dotaMatchId.toString(),
      ].join(' ').toLowerCase();
}
