import '../../../core/utils/app_date_formatter.dart';

/// Contrato enxuto (Context-Specific DTO) retornado ao travar ou destravar o envio de resultados de um torneio.
class TournamentResultLockDto {
  final String tournamentId;
  final bool isResultSubmissionLocked;
  final String? resultLockReason;
  final DateTime? resultLockedAtUtc;
  final int version;
  final DateTime? lastUpdatedAtUtc;

  const TournamentResultLockDto({
    required this.tournamentId,
    required this.isResultSubmissionLocked,
    this.resultLockReason,
    this.resultLockedAtUtc,
    this.version = 1,
    this.lastUpdatedAtUtc,
  });

  factory TournamentResultLockDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? (json['data'] as Map<String, dynamic>)
        : json;

    return TournamentResultLockDto(
      tournamentId: target['tournamentId']?.toString() ?? '',
      isResultSubmissionLocked:
          target['isResultSubmissionLocked'] as bool? ?? false,
      resultLockReason: target['resultLockReason']?.toString(),
      resultLockedAtUtc: AppDateFormatter.tryParse(target['resultLockedAtUtc']),
      version: (target['version'] as num?)?.toInt() ?? 1,
      lastUpdatedAtUtc: AppDateFormatter.tryParse(target['lastUpdatedAtUtc']),
    );
  }
}
