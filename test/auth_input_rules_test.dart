import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/utils/auth_input_rules.dart';

void main() {
  group('AuthInputRules.validateDisplayName', () {
    test('aceita nicks válidos entre 2 e 24 caracteres', () {
      expect(AuthInputRules.validateDisplayName('ab'), isNull);
      expect(AuthInputRules.validateDisplayName('Player_01-BR'), isNull);
      expect(AuthInputRules.validateDisplayName('eu.souza'), isNull);
      expect(AuthInputRules.validateDisplayName('Player.01-BR'), isNull);
      expect(AuthInputRules.validateDisplayName('a' * 24), isNull);
    });

    test('rejeita vazio, menor que 2, maior que 24 ou com espaços/especiais', () {
      expect(AuthInputRules.validateDisplayName(''), isNotNull);
      expect(AuthInputRules.validateDisplayName('a'), isNotNull);
      expect(AuthInputRules.validateDisplayName('a' * 25), isNotNull);
      expect(AuthInputRules.validateDisplayName('Nick Espaco'), isNotNull);
      expect(AuthInputRules.validateDisplayName('Nick@123'), isNotNull);
    });
  });

  group('AuthInputRules.validateRegisterPassword', () {
    test('aceita senhas ASCII sem espaço entre 8 e 24 caracteres', () {
      expect(AuthInputRules.validateRegisterPassword('Abcd123!'), isNull);
      expect(AuthInputRules.validateRegisterPassword('a' * 24), isNull);
    });

    test('rejeita < 8, > 24, espaços, acentos ou emojis', () {
      expect(AuthInputRules.validateRegisterPassword('1234567'), isNotNull);
      expect(AuthInputRules.validateRegisterPassword('a' * 25), isNotNull);
      expect(AuthInputRules.validateRegisterPassword('Abcd 1234'), isNotNull);
      expect(AuthInputRules.validateRegisterPassword('Senhá1234'), isNotNull);
      expect(AuthInputRules.validateRegisterPassword('Senha123🔥'), isNotNull);
    });
  });

  group('AuthInputRules.validateLoginIdentifier & validateLoginPassword', () {
    test('aceita identificador válido e senha legada (6..128) ASCII', () {
      expect(AuthInputRules.validateLoginIdentifier('admin@tsurus.gg'), isNull);
      expect(AuthInputRules.validateLoginPassword('123456'), isNull);
      expect(AuthInputRules.validateLoginPassword('a' * 128), isNull);
    });

    test('rejeita espaços, emojis e limites excedidos no login', () {
      expect(AuthInputRules.validateLoginIdentifier('user name'), isNotNull);
      expect(AuthInputRules.validateLoginIdentifier('user🔥'), isNotNull);
      expect(AuthInputRules.validateLoginPassword('12345'), isNotNull);
      expect(AuthInputRules.validateLoginPassword('a' * 129), isNotNull);
      expect(AuthInputRules.validateLoginPassword('pass word'), isNotNull);
      expect(AuthInputRules.validateLoginPassword('pass🔥12'), isNotNull);
    });
  });

  group('AuthInputRules.validateSafeReason', () {
    test('aceita vazio, acentos PT-BR e pontuação comum até 300 chars', () {
      expect(AuthInputRules.validateSafeReason(''), isNull);
      expect(
        AuthInputRules.validateSafeReason(
          'Conta Steam divergente! Favor enviar o perfil correto (ID: 123).',
        ),
        isNull,
      );
      expect(AuthInputRules.validateSafeReason('a' * 300), isNull);
    });

    test('rejeita > 300 chars e emojis', () {
      expect(AuthInputRules.validateSafeReason('a' * 301), isNotNull);
      expect(AuthInputRules.validateSafeReason('Recusado ❌'), isNotNull);
    });
  });
}
