import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/utils/tournament_input_rules.dart';

void main() {
  group('TournamentInputRules.validateTeamName', () {
    test('aceita nomes de equipe válidos entre 2 e 40 caracteres', () {
      expect(TournamentInputRules.validateTeamName('TS'), isNull);
      expect(TournamentInputRules.validateTeamName('Team [Spirit] - BR_1.'), isNull);
      expect(TournamentInputRules.validateTeamName('a' * 40), isNull);
    });

    test('rejeita vazio, < 2, > 40 ou com emojis/caracteres inválidos', () {
      expect(TournamentInputRules.validateTeamName(''), isNotNull);
      expect(TournamentInputRules.validateTeamName('A'), isNotNull);
      expect(TournamentInputRules.validateTeamName('a' * 41), isNotNull);
      expect(TournamentInputRules.validateTeamName('Team 🔥'), isNotNull);
    });
  });

  group('TournamentInputRules.validateTournamentName', () {
    test('aceita nomes de torneio válidos entre 3 e 60 caracteres', () {
      expect(TournamentInputRules.validateTournamentName('Cup'), isNull);
      expect(TournamentInputRules.validateTournamentName('Tsurus Cup [S1] - Edição 2026'), isNull);
      expect(TournamentInputRules.validateTournamentName('a' * 60), isNull);
    });

    test('rejeita vazio, < 3, > 60 ou com emojis/caracteres inválidos', () {
      expect(TournamentInputRules.validateTournamentName(''), isNotNull);
      expect(TournamentInputRules.validateTournamentName('AB'), isNotNull);
      expect(TournamentInputRules.validateTournamentName('a' * 61), isNotNull);
      expect(TournamentInputRules.validateTournamentName('Copa 🏆'), isNotNull);
    });
  });

  group('TournamentInputRules.validateSecurityMessage', () {
    test('aceita vazio e texto seguro PT-BR até 1000 chars', () {
      expect(TournamentInputRules.validateSecurityMessage(''), isNull);
      expect(
        TournamentInputRules.validateSecurityMessage(
          'Manutenção programada para hoje às 20h! Retorno em breve.',
        ),
        isNull,
      );
      expect(TournamentInputRules.validateSecurityMessage('a' * 1000), isNull);
    });

    test('rejeita > 1000 chars ou emojis', () {
      expect(TournamentInputRules.validateSecurityMessage('a' * 1001), isNotNull);
      expect(TournamentInputRules.validateSecurityMessage('Aviso ⚠️'), isNotNull);
    });
  });
}
