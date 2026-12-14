/// DTO de resposta do upload de replay (`UploadMatchReplayResult.cs`).
class UploadReplayResponseDto {
  final int dotaMatchId;
  final String winnerTeamId;
  final String winnerTeamName;
  final int gameNumber;
  final int durationSeconds;
  final int scoreTeamA;
  final int scoreTeamB;
  final String status;
  final String message;
  final bool isPendingApproval;
  final String? pendingSubmissionId;

  const UploadReplayResponseDto({
    required this.dotaMatchId,
    required this.winnerTeamId,
    required this.winnerTeamName,
    required this.gameNumber,
    required this.durationSeconds,
    required this.scoreTeamA,
    required this.scoreTeamB,
    required this.status,
    required this.message,
    this.isPendingApproval = false,
    this.pendingSubmissionId,
  });

  factory UploadReplayResponseDto.fromJson(Map<String, dynamic> json) {
    final rawSubId = json['pendingSubmissionId']?.toString().trim();
    return UploadReplayResponseDto(
      dotaMatchId: (json['dotaMatchId'] as num?)?.toInt() ?? 0,
      winnerTeamId: json['winnerTeamId']?.toString() ?? '',
      winnerTeamName: json['winnerTeamName']?.toString() ?? '',
      gameNumber: (json['gameNumber'] as num?)?.toInt() ?? 1,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      scoreTeamA: (json['scoreTeamA'] as num?)?.toInt() ?? 0,
      scoreTeamB: (json['scoreTeamB'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isPendingApproval: json['isPendingApproval'] as bool? ?? false,
      pendingSubmissionId:
          rawSubId != null && rawSubId.isNotEmpty ? rawSubId : null,
    );
  }
}
