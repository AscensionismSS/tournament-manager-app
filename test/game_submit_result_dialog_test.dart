import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/core/theme/theme.dart';
import 'package:tournament_creator_front/core/utils/game_duration_input_formatter.dart';
import 'package:tournament_creator_front/core/utils/tournament_input_rules.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_game_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/match_series_summary_dto.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_team_dto.dart';
import 'package:tournament_creator_front/features/tournaments/presentation/widgets/match_details/game_submit_result_dialog.dart';

MatchSeriesSummaryDto _buildSeries({
  List<MatchGameSummaryDto> games = const [],
}) {
  return MatchSeriesSummaryDto(
    id: 'series-1',
    tournamentId: 'tour-1',
    slotCode: 'PO_R1_M1',
    format: 'Bo3',
    status: 'InProgress',
    teamAId: 'team-a',
    teamAName: 'Time Alpha',
    teamBId: 'team-b',
    teamBName: 'Time Beta',
    scoreTeamA: 1,
    scoreTeamB: 0,
    games: games,
  );
}

MatchGameSummaryDto _buildExistingGame() {
  return const MatchGameSummaryDto(
    id: 'game-1',
    gameNumber: 1,
    resultSource: 'Manual',
    winnerTeamId: 'team-a',
    durationSeconds: 42 * 60 + 15,
    teamAKills: 31,
    teamBKills: 18,
    firstPickTeamId: 'team-b',
  );
}

Future<void> _pumpHost(
  WidgetTester tester, {
  required MatchSeriesSummaryDto series,
  required int gameNumber,
  MatchGameSummaryDto? existingGame,
  bool isEditing = false,
  List<TournamentTeamDto>? tournamentTeams,
  required ValueChanged<GameSubmitResultPayload?> onResult,
}) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                final res = await GameSubmitResultDialog.show(
                  context,
                  series: series,
                  gameNumber: gameNumber,
                  existingGame: existingGame,
                  isEditing: isEditing,
                  tournamentTeams: tournamentTeams,
                );
                onResult(res);
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

void main() {
  group('GameSubmitResultDialog Tests', () {
    testWidgets(
      'renders header MD badge, read-only score strip in Replay (.dem) tab without zip',
      (tester) async {
        GameSubmitResultPayload? result;

        await _pumpHost(
          tester,
          series: _buildSeries(),
          gameNumber: 2,
          onResult: (r) => result = r,
        );

        expect(find.text('GAME #2 • ENVIAR RESULTADO'), findsOneWidget);
        expect(find.text('MD3'), findsOneWidget);
        expect(find.text('PLACAR ATUAL DA SÉRIE'), findsOneWidget);
        expect(find.text('Time Alpha'), findsWidgets);
        expect(find.text('1 - 0'), findsOneWidget);
        expect(find.text('Time Beta'), findsWidgets);
        expect(find.text('RECOMENDADO'), findsOneWidget);
        expect(find.text('SELECIONAR ARQUIVO .DEM'), findsOneWidget);
        expect(find.textContaining('.zip'), findsNothing);
        expect(find.textContaining('.ZIP'), findsNothing);

        // Abas Replay / Manual ficam acima do placar
        expect(
          tester.getTopLeft(find.text('REPLAY (.DEM)')).dy <
              tester.getTopLeft(find.text('PLACAR ATUAL DA SÉRIE')).dy,
          isTrue,
        );

        // Na aba Replay (.dem), tocar no time não ativa seleção nem prévia
        await tester.tap(find.text('Time Beta').first);
        await tester.pumpAndSettle();
        expect(find.text('1 - 1'), findsNothing);

        await tester.tap(find.text('SELECIONAR ARQUIVO .DEM'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.replay);
      },
    );

    testWidgets(
      'Manual / W.O. uses top score strip as interactive winner selector with live preview and W.O. toggle',
      (tester) async {
        GameSubmitResultPayload? result;

        await _pumpHost(
          tester,
          series: _buildSeries(),
          gameNumber: 2,
          tournamentTeams: const [
            TournamentTeamDto(id: 'team-a', name: 'Time Alpha'),
            TournamentTeamDto(id: 'team-b', name: 'Time Beta'),
          ],
          onResult: (r) => result = r,
        );

        await tester.tap(find.text('MANUAL / W.O.'));
        await tester.pumpAndSettle();

        // Botões duplicados removidos; faixa do topo vira seletor com placar único (sem duplicar)
        expect(find.text('SELECIONE A EQUIPE VENCEDORA'), findsNothing);
        expect(find.text('TOQUE NO TIME VENCEDOR DO MAPA'), findsOneWidget);
        expect(find.text('1 - 0'), findsNothing);
        expect(find.text('2 - 0'), findsOneWidget);

        // Seleciona Time Beta no placar do topo -> placar muda diretamente para 1 - 1
        await tester.tap(find.text('Time Beta').first);
        await tester.pumpAndSettle();
        expect(find.text('2 - 0'), findsNothing);
        expect(find.text('1 - 1'), findsOneWidget);

        // Digita 22 abates para o Time Alpha antes de ligar Aplicar W.O.
        final killsField =
            find.widgetWithText(TextFormField, 'Abates Time Alpha');
        expect(killsField, findsOneWidget);
        await tester.enterText(killsField, '22');
        await tester.pumpAndSettle();
        expect(find.text('22'), findsOneWidget);

        // Liga o switch de Aplicar W.O.
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.text('CONFIRMAR W.O.'), findsOneWidget);
        expect(find.text('22'), findsNothing);
        final disabledField = tester.widget<TextFormField>(killsField);
        expect(disabledField.enabled, isFalse);

        await tester.tap(find.text('CONFIRMAR W.O.'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.walkover);
        expect(result!.winnerTeamId, 'team-b');
        expect(result!.durationSeconds, isNull);
        expect(result!.teamAKills, isNull);
        expect(result!.teamBKills, isNull);
        expect(result!.firstPickTeamId, isNull);
      },
    );

    testWidgets(
      'edit mode pre-fills existingGame, previews score swap and returns manual payload',
      (tester) async {
        GameSubmitResultPayload? result;
        final existing = _buildExistingGame();

        await _pumpHost(
          tester,
          series: _buildSeries(games: [existing]),
          gameNumber: 1,
          existingGame: existing,
          isEditing: true,
          onResult: (r) => result = r,
        );

        expect(find.text('GAME #1 • EDITAR RESULTADO'), findsOneWidget);
        expect(find.text('TOQUE NO TIME VENCEDOR DO MAPA'), findsOneWidget);
        expect(find.text('42:15'), findsOneWidget);
        expect(find.text('31'), findsOneWidget);
        expect(find.text('18'), findsOneWidget);
        expect(find.text('SALVAR ALTERAÇÕES'), findsOneWidget);

        // Sem alterar vencedor, não há seta de prévia (placar permanece 1 - 0)
        expect(find.text('1 - 0'), findsOneWidget);
        expect(find.text('0 - 1'), findsNothing);

        // Trocar vencedor para Time Beta recalcula prévia de 1 - 0 para 0 - 1
        await tester.tap(find.text('Time Beta').first);
        await tester.pumpAndSettle();
        expect(find.text('0 - 1'), findsOneWidget);

        await tester.tap(find.text('SALVAR ALTERAÇÕES'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.manual);
        expect(result!.winnerTeamId, 'team-b');
        expect(result!.durationSeconds, 42 * 60 + 15);
        expect(result!.teamAKills, 31);
        expect(result!.teamBKills, 18);
        expect(result!.firstPickTeamId, 'team-b');
      },
    );

    testWidgets(
      'edit mode moves destructive actions to dedicated REVERTER tab with AppConfirmDialog',
      (tester) async {
        GameSubmitResultPayload? result;
        final existing1 = _buildExistingGame();
        const existing2 = MatchGameSummaryDto(
          id: 'game-2',
          gameNumber: 2,
          resultSource: 'Manual',
          winnerTeamId: 'team-b',
          durationSeconds: 30 * 60,
          teamAKills: 14,
          teamBKills: 25,
        );

        await _pumpHost(
          tester,
          series: _buildSeries(games: [existing1, existing2]),
          gameNumber: 2,
          existingGame: existing2,
          isEditing: true,
          onResult: (r) => result = r,
        );

        // Rodapé antigo removido; aba REVERTER visível no topo
        expect(find.text('AÇÕES DE REVERSÃO'), findsNothing);
        expect(find.text('REVERTER'), findsOneWidget);

        // Troca para a aba REVERTER no último mapa de uma série multi-mapa
        await tester.tap(find.text('REVERTER'));
        await tester.pumpAndSettle();

        expect(find.text('PLACAR ATUAL DA SÉRIE'), findsOneWidget);
        expect(find.text('Desfazer Último Mapa'), findsOneWidget);
        expect(find.text('Reverter Série Completa'), findsOneWidget);

        // 1. Testar Desfazer Último Mapa (cancelar mantém modal aberto, confirmar retorna)
        await tester.tap(find.text('Desfazer Último Mapa'));
        await tester.pumpAndSettle();
        expect(find.text('DESFAZER MAPA'), findsOneWidget);

        await tester.tap(find.text('VOLTAR'));
        await tester.pumpAndSettle();
        expect(result, isNull);
        expect(find.text('GAME #2 • EDITAR RESULTADO'), findsOneWidget);

        await tester.tap(find.text('Desfazer Último Mapa'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('DESFAZER MAPA'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.undoLastGame);

        // 2. Reabrir, ir para aba REVERTER e testar Reverter Série Completa
        result = null;
        await tester.tap(find.text('OPEN'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('REVERTER'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Reverter Série Completa'));
        await tester.pumpAndSettle();
        expect(find.text('REVERTER SÉRIE'), findsOneWidget);

        await tester.tap(find.text('REVERTER SÉRIE'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.rollbackSeries);
      },
    );

    testWidgets(
      'edit mode locks winner swap and hides Desfazer Último Mapa when editing a previous game in multi-game series',
      (tester) async {
        GameSubmitResultPayload? result;
        final existing1 = _buildExistingGame();
        const existing2 = MatchGameSummaryDto(
          id: 'game-2',
          gameNumber: 2,
          resultSource: 'Manual',
          winnerTeamId: 'team-b',
          durationSeconds: 30 * 60,
          teamAKills: 14,
          teamBKills: 25,
        );

        await _pumpHost(
          tester,
          series: _buildSeries(games: [existing1, existing2]),
          gameNumber: 1,
          existingGame: existing1,
          isEditing: true,
          onResult: (r) => result = r,
        );

        expect(
          find.text('VENCEDOR TRAVADO — DESFAÇA OS MAPAS SEGUINTES'),
          findsOneWidget,
        );

        // Tocar no outro time não altera o vencedor nem o placar
        await tester.tap(find.text('Time Beta').first);
        await tester.pumpAndSettle();
        expect(find.text('1 - 0'), findsOneWidget);
        expect(find.text('0 - 1'), findsNothing);

        // Aba REVERTER oculta Desfazer Último Mapa por não ser o último mapa
        await tester.tap(find.text('REVERTER'));
        await tester.pumpAndSettle();
        expect(find.text('Desfazer Último Mapa'), findsNothing);
        expect(find.text('Reverter Série Completa'), findsOneWidget);

        // Volta para MANUAL / W.O. e salva edição de stats mantendo winner original
        await tester.tap(find.text('MANUAL / W.O.'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SALVAR ALTERAÇÕES'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.mode, GameSubmitResultMode.manual);
        expect(result!.winnerTeamId, 'team-a');
      },
    );

    testWidgets(
      'edit mode hides Desfazer Último Mapa when series has only 1 game',
      (tester) async {
        final existing1 = _buildExistingGame();

        await _pumpHost(
          tester,
          series: _buildSeries(games: [existing1]),
          gameNumber: 1,
          existingGame: existing1,
          isEditing: true,
          onResult: (_) {},
        );

        await tester.tap(find.text('REVERTER'));
        await tester.pumpAndSettle();

        expect(find.text('Desfazer Último Mapa'), findsNothing);
        expect(find.text('Reverter Série Completa'), findsOneWidget);
      },
    );

    test('TournamentInputRules enforces 3-digit kills (0..999) and H:MM:SS max 9:59:59', () {
      expect(TournamentInputRules.parseGameDurationSeconds('35:40'), 35 * 60 + 40);
      expect(TournamentInputRules.parseGameDurationSeconds('1:05:30'), 3600 + 5 * 60 + 30);
      expect(TournamentInputRules.parseGameDurationSeconds('9:59:59'), 35999);
      expect(TournamentInputRules.parseGameDurationSeconds('10:00:00'), isNull);
      expect(TournamentInputRules.parseGameDurationSeconds('00:00'), isNull);
      expect(TournamentInputRules.parseGameDurationSeconds('31213:00'), isNull);

      expect(TournamentInputRules.formatGameDuration(35 * 60 + 40), '35:40');
      expect(TournamentInputRules.formatGameDuration(3600 + 5 * 60 + 30), '1:05:30');
      expect(TournamentInputRules.formatGameDuration(35999), '9:59:59');

      expect(TournamentInputRules.validateGameKills('0'), isNull);
      expect(TournamentInputRules.validateGameKills('999'), isNull);
      expect(TournamentInputRules.validateGameKills('1000'), isNotNull);
    });

    test('GameDurationInputFormatter auto-formats 4 digits as MM:SS and 5 digits as H:MM:SS', () {
      const formatter = GameDurationInputFormatter();

      TextEditingValue typeDigit(TextEditingValue current, String digit) {
        final nextText = current.text + digit;
        return formatter.formatEditUpdate(
          current,
          TextEditingValue(
            text: nextText,
            selection: TextSelection.collapsed(offset: nextText.length),
          ),
        );
      }

      TextEditingValue backspaceEnd(TextEditingValue current) {
        final nextText =
            current.text.substring(0, current.text.length - 1);
        return formatter.formatEditUpdate(
          current,
          TextEditingValue(
            text: nextText,
            selection: TextSelection.collapsed(offset: nextText.length),
          ),
        );
      }

      // Digitação progressiva: 2 -> 23 -> 2:32 -> 23:24 -> 1:23:24
      var value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
      value = typeDigit(value, '1');
      expect(value.text, '1');
      value = typeDigit(value, '2');
      expect(value.text, '12');
      value = typeDigit(value, '3');
      expect(value.text, '1:23');
      value = typeDigit(value, '2');
      expect(value.text, '12:32');
      value = typeDigit(value, '4');
      expect(value.text, '1:23:24');
      expect(value.selection.baseOffset, value.text.length);

      // Bloqueia o 6º dígito quando já há 5 dígitos
      final sixth = typeDigit(value, '9');
      expect(sixth.text, '1:23:24');

      // Backspace progressivo a partir de 1:23:24
      value = backspaceEnd(value);
      expect(value.text, '12:32');
      value = backspaceEnd(value);
      expect(value.text, '1:23');
      value = backspaceEnd(value);
      expect(value.text, '12');
      value = backspaceEnd(value);
      expect(value.text, '1');
      value = backspaceEnd(value);
      expect(value.text, '');

      // Colagem com pontuação e excesso de dígitos
      final pastedFormatted = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '35:40',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(pastedFormatted.text, '35:40');

      final pastedFive = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '1:05:30',
          selection: TextSelection.collapsed(offset: 7),
        ),
      );
      expect(pastedFive.text, '1:05:30');

      final pastedOverflow = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '123456',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      expect(pastedOverflow.text, '1:23:45');

      // Backspace diretamente sobre ':' (23:|24 -> 2:24 com cursor após '2')
      final afterColonDelete = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '23:24',
          selection: TextSelection.collapsed(offset: 3),
        ),
        const TextEditingValue(
          text: '2324',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      expect(afterColonDelete.text, '2:24');
      expect(afterColonDelete.selection.baseOffset, 1);
    });
  });
}
