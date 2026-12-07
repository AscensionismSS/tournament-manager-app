import 'auth_input_rules.dart';

/// Regras centralizadas de validação de entrada para torneios, equipes e segurança.
/// Espelha exatamente os contratos do backend (`TournamentInputRules.cs`).
abstract final class TournamentInputRules {
  static const int teamNameMinLength = 2;
  static const int teamNameMaxLength = 40;

  static const int tournamentNameMinLength = 3;
  static const int tournamentNameMaxLength = 60;

  static const int securityMessageMaxLength = 1000;

  static const int maxGameKills = 999;

  /// 9:59:59 em segundos (1 dígito para hora, 2 para minutos, 2 para segundos).
  static const int maxGameDurationSeconds = 9 * 3600 + 59 * 60 + 59;

  /// Aceita `MM:SS` (ex: `35:40`) ou `H:MM:SS` (ex: `1:05:30`, máx `9:59:59`).
  static final RegExp gameDurationRegex = RegExp(
    r'^([0-9]:[0-5][0-9]:[0-5][0-9]|[0-5]?[0-9]:[0-5][0-9])$',
  );

  /// Letras (incluindo acentos PT-BR), números, espaço, '-', '_', '.', '[' e ']'.
  /// Bloqueia emojis, caracteres de controle/invisíveis e alfabetos não-latinos.
  static final RegExp teamAndTournamentNameRegex =
      RegExp(r'^[a-zA-Z0-9À-ÖØ-öø-ÿ\s._\[\]-]+$');

  static String? validateTeamName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Informe o nome da equipe.';
    }
    if (trimmed.length < teamNameMinLength) {
      return 'O nome da equipe deve ter no mínimo $teamNameMinLength caracteres.';
    }
    if (trimmed.length > teamNameMaxLength) {
      return 'O nome da equipe pode ter no máximo $teamNameMaxLength caracteres.';
    }
    if (!teamAndTournamentNameRegex.hasMatch(trimmed)) {
      return 'O nome da equipe contém caracteres inválidos ou não permitidos.';
    }
    return null;
  }

  static String? validateTournamentName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Digite o nome do campeonato.';
    }
    if (trimmed.length < tournamentNameMinLength) {
      return 'O nome do campeonato deve ter no mínimo $tournamentNameMinLength caracteres.';
    }
    if (trimmed.length > tournamentNameMaxLength) {
      return 'O nome do campeonato pode ter no máximo $tournamentNameMaxLength caracteres.';
    }
    if (!teamAndTournamentNameRegex.hasMatch(trimmed)) {
      return 'O nome do campeonato contém caracteres inválidos ou não permitidos.';
    }
    return null;
  }

  static String? validateSecurityMessage(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > securityMessageMaxLength) {
      return 'A mensagem de motivo não pode ultrapassar $securityMessageMaxLength caracteres.';
    }
    if (!AuthInputRules.safeReasonRegex.hasMatch(trimmed)) {
      return 'A mensagem de motivo contém emojis ou caracteres não permitidos.';
    }
    return null;
  }

  static int? parseGameDurationSeconds(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (!gameDurationRegex.hasMatch(trimmed)) return null;
    final parts = trimmed.split(':').map(int.parse).toList();
    final int totalSeconds;
    if (parts.length == 2) {
      totalSeconds = (parts[0] * 60) + parts[1];
    } else if (parts.length == 3) {
      totalSeconds = (parts[0] * 3600) + (parts[1] * 60) + parts[2];
    } else {
      return null;
    }
    if (totalSeconds <= 0 || totalSeconds > maxGameDurationSeconds) {
      return null;
    }
    return totalSeconds;
  }

  static String formatGameDuration(int durationSeconds) {
    if (durationSeconds <= 0) return '--:--';
    final hours = durationSeconds ~/ 3600;
    final minutes = (durationSeconds % 3600) ~/ 60;
    final seconds = durationSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  static String? validateGameDuration(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Informe a duração.';
    }
    if (parseGameDurationSeconds(trimmed) == null) {
      return 'Use MM:SS ou H:MM:SS (máx. 9:59:59).';
    }
    return null;
  }

  static String? validateGameKills(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Obrigatório';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > maxGameKills) {
      return '0 a $maxGameKills';
    }
    return null;
  }
}
