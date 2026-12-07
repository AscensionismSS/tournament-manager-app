/// Contrato enxuto (Context-Specific DTO) retornado exclusivamente ao alterar o status de ativação de um membro.
class MemberStatusUpdatedDto {
  final String userId;
  final bool isActive;
  final String? statusReason;

  const MemberStatusUpdatedDto({
    required this.userId,
    required this.isActive,
    this.statusReason,
  });

  factory MemberStatusUpdatedDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? (json['data'] as Map<String, dynamic>)
        : json;

    final bool isActive = target['isActive'] == true ||
        target['isActive']?.toString().toLowerCase() == 'true';

    return MemberStatusUpdatedDto(
      userId: target['userId']?.toString() ?? '',
      isActive: isActive,
      statusReason: target['statusReason']?.toString(),
    );
  }
}
