/// Regras centralizadas de validação de entrada para autenticação e recuperação.
/// Espelha exatamente os contratos do backend (`AuthInputRules.cs` e `User.cs`).
abstract final class AuthInputRules {
  static const int displayNameMinLength = 2;
  static const int displayNameMaxLength = 24;

  static const int registerPasswordMinLength = 8;
  static const int registerPasswordMaxLength = 24;

  static const int loginPasswordMinLength = 6;
  static const int loginPasswordMaxLength = 128;

  static const int identifierMaxLength = 254;
  static const int reasonMaxLength = 300;
  static const int searchMaxLength = 100;
  static const int twitchInputMaxLength = 256;

  static final RegExp displayNameRegex = RegExp(r'^[a-zA-Z0-9._-]+$');
  static final RegExp twitchLoginRegex = RegExp(r'^[a-z0-9][a-z0-9_]{2,24}$');
  static final RegExp _controlCharsRegex = RegExp(r'[\x00-\x1F\x7F]');

  /// ASCII imprimível sem espaços (0x21 '!' até 0x7E '~'): bloqueia espaços,
  /// emojis, caracteres de controle/invisíveis e alfabetos fora do ASCII padrão.
  static final RegExp asciiPrintableNoSpacesRegex = RegExp(r'^[\x21-\x7E]+$');

  /// Texto seguro em português/ASCII (letras com acentos PT-BR, números, espaços
  /// e pontuação comum), bloqueando emojis e caracteres de controle.
  static final RegExp safeReasonRegex =
      RegExp(r'''^[a-zA-Z0-9À-ÖØ-öø-ÿ\s.,;:!?()\[\]'"/_-]+$''');

  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Informe seu nickname.';
    }
    if (trimmed.length < displayNameMinLength) {
      return 'O nickname deve ter pelo menos $displayNameMinLength caracteres.';
    }
    if (trimmed.length > displayNameMaxLength) {
      return 'O nickname não pode ultrapassar $displayNameMaxLength caracteres.';
    }
    if (!displayNameRegex.hasMatch(trimmed)) {
      return 'Use apenas letras, números, ., - e _ (sem espaços).';
    }
    return null;
  }

  static String? validateRegisterPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe uma senha.';
    }
    if (value.length < registerPasswordMinLength) {
      return 'A senha deve ter no mínimo $registerPasswordMinLength caracteres.';
    }
    if (value.length > registerPasswordMaxLength) {
      return 'A senha deve ter no máximo $registerPasswordMaxLength caracteres.';
    }
    if (!asciiPrintableNoSpacesRegex.hasMatch(value)) {
      return 'Use apenas caracteres ASCII padrão, sem espaços, emojis ou acentos.';
    }
    return null;
  }

  static String? validateLoginIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Informe o login ou e-mail.';
    }
    if (trimmed.length > identifierMaxLength) {
      return 'O identificador deve ter no máximo $identifierMaxLength caracteres.';
    }
    if (!asciiPrintableNoSpacesRegex.hasMatch(trimmed)) {
      return 'O login ou e-mail contém caracteres inválidos ou espaços.';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe a sua senha.';
    }
    if (value.length < loginPasswordMinLength) {
      return 'A senha deve ter no mínimo $loginPasswordMinLength caracteres.';
    }
    if (value.length > loginPasswordMaxLength) {
      return 'A senha deve ter no máximo $loginPasswordMaxLength caracteres.';
    }
    if (!asciiPrintableNoSpacesRegex.hasMatch(value)) {
      return 'A senha contém caracteres inválidos ou espaços.';
    }
    return null;
  }

  static String? validateSafeReason(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > reasonMaxLength) {
      return 'O motivo deve ter no máximo $reasonMaxLength caracteres.';
    }
    if (!safeReasonRegex.hasMatch(trimmed)) {
      return 'O motivo contém emojis ou caracteres não permitidos.';
    }
    return null;
  }

  /// Valida nick, `@nick` ou link da Twitch alinhado ao hardening do Backend (`User.NormalizeTwitchLogin`).
  static String? validateTwitchChannel(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > twitchInputMaxLength) {
      return 'O canal ou link da Twitch deve ter no máximo $twitchInputMaxLength caracteres.';
    }
    if (_controlCharsRegex.hasMatch(trimmed)) {
      return 'O canal da Twitch contém caracteres inválidos.';
    }

    final lower = trimmed.toLowerCase();
    final bool looksLikeUrl = trimmed.contains('://') ||
        lower.startsWith('twitch.tv/') ||
        lower.startsWith('www.twitch.tv/') ||
        lower.startsWith('m.twitch.tv/');

    String candidate;
    if (looksLikeUrl) {
      final rawUrl = trimmed.contains('://') ? trimmed : 'https://$trimmed';
      final uri = Uri.tryParse(rawUrl);
      if (uri == null ||
          (uri.scheme != 'http' && uri.scheme != 'https') ||
          uri.userInfo.isNotEmpty) {
        return 'Link da Twitch inválido. Use apenas http(s)://twitch.tv/seucanal.';
      }
      final bool hasCustomPort = uri.hasPort &&
          !((uri.scheme == 'http' && uri.port == 80) ||
              (uri.scheme == 'https' && uri.port == 443));
      if (hasCustomPort) {
        return 'Link da Twitch inválido. Não informe porta na URL.';
      }
      const allowedHosts = {'twitch.tv', 'www.twitch.tv', 'm.twitch.tv'};
      if (!allowedHosts.contains(uri.host.toLowerCase())) {
        return 'O link informado deve pertencer ao domínio twitch.tv.';
      }
      final segments =
          uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
      if (segments.isEmpty) {
        return 'Canal da Twitch inválido. Informe apenas o nome do canal ou o link completo da Twitch.';
      }
      candidate = segments.first;
    } else {
      candidate = trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;
    }

    final normalized = candidate.trim().toLowerCase();
    if (!twitchLoginRegex.hasMatch(normalized)) {
      return 'Canal da Twitch inválido. Use apenas letras, números e "_" (3 a 25 caracteres, sem iniciar com "_") ou um link válido da twitch.tv.';
    }
    return null;
  }
}
