/// Contrato específico de status de vinculação da Twitch (`PUT`/`DELETE /api/v1/auth/twitch`).
class TwitchLinkStatusDto {
  final String userId;
  final String? twitchLogin;
  final String? twitchChannelUrl;
  final bool isTwitchLinked;
  final bool showInTsurusLive;

  const TwitchLinkStatusDto({
    required this.userId,
    this.twitchLogin,
    this.twitchChannelUrl,
    this.isTwitchLinked = false,
    this.showInTsurusLive = true,
  });

  factory TwitchLinkStatusDto.fromJson(Map<String, dynamic> json) {
    final target = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawLogin =
        (target['twitchLogin'] ?? target['TwitchLogin'])?.toString().trim();
    final String? twitchLogin =
        (rawLogin != null && rawLogin.isNotEmpty) ? rawLogin : null;

    final rawUrl = (target['twitchChannelUrl'] ?? target['TwitchChannelUrl'])
        ?.toString()
        .trim();
    final String? twitchChannelUrl = (rawUrl != null && rawUrl.isNotEmpty)
        ? rawUrl
        : (twitchLogin != null ? 'https://www.twitch.tv/$twitchLogin' : null);

    final rawLinked = target['isTwitchLinked'] ?? target['IsTwitchLinked'];
    final bool isTwitchLinked = rawLinked != null
        ? (rawLinked == true ||
            rawLinked.toString().toLowerCase() == 'true')
        : twitchLogin != null;

    final rawShowInLive =
        target['showInTsurusLive'] ?? target['ShowInTsurusLive'];
    final bool showInTsurusLive = rawShowInLive == null
        ? true
        : (rawShowInLive == true ||
            rawShowInLive.toString().toLowerCase() == 'true');

    return TwitchLinkStatusDto(
      userId: (target['userId'] ?? target['UserId'])?.toString() ?? '',
      twitchLogin: twitchLogin,
      twitchChannelUrl: twitchChannelUrl,
      isTwitchLinked: isTwitchLinked,
      showInTsurusLive: showInTsurusLive,
    );
  }

  /// Retorna o patch pronto para `TokenStorage.updateSessionProfile`.
  Map<String, dynamic> toProfilePatchJson() => {
        'twitchLogin': twitchLogin,
        'twitchChannelUrl': twitchChannelUrl,
        'isTwitchLinked': isTwitchLinked,
        'showInTsurusLive': showInTsurusLive,
      };
}
