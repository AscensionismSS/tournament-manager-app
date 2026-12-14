import 'package:flutter/material.dart';
import '../../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../core/utils/tournament_input_rules.dart';
import '../../../models/match_game_summary_dto.dart';
import '../../../models/match_series_summary_dto.dart';
import '../../../models/tournament_team_dto.dart';
import 'game_series_context_strip.dart';
import 'game_submit_manual_section.dart';
import 'game_submit_replay_section.dart';
import 'game_submit_revert_section.dart';

enum GameSubmitResultMode {
  replay,
  manual,
  walkover,
  undoLastGame,
  rollbackSeries,
}

/// Retorno imutável e tipado do [GameSubmitResultDialog].
class GameSubmitResultPayload {
  final GameSubmitResultMode mode;
  final String? winnerTeamId;
  final int? durationSeconds;
  final int? teamAKills;
  final int? teamBKills;
  final String? firstPickTeamId;

  const GameSubmitResultPayload._({
    required this.mode,
    this.winnerTeamId,
    this.durationSeconds,
    this.teamAKills,
    this.teamBKills,
    this.firstPickTeamId,
  });

  const GameSubmitResultPayload.replay()
      : this._(mode: GameSubmitResultMode.replay);

  const GameSubmitResultPayload.walkover({
    required String winnerTeamId,
  }) : this._(
          mode: GameSubmitResultMode.walkover,
          winnerTeamId: winnerTeamId,
        );

  const GameSubmitResultPayload.manual({
    required String winnerTeamId,
    required int durationSeconds,
    required int teamAKills,
    required int teamBKills,
    String? firstPickTeamId,
  }) : this._(
          mode: GameSubmitResultMode.manual,
          winnerTeamId: winnerTeamId,
          durationSeconds: durationSeconds,
          teamAKills: teamAKills,
          teamBKills: teamBKills,
          firstPickTeamId: firstPickTeamId,
        );

  const GameSubmitResultPayload.undoLastGame()
      : this._(mode: GameSubmitResultMode.undoLastGame);

  const GameSubmitResultPayload.rollbackSeries()
      : this._(mode: GameSubmitResultMode.rollbackSeries);
}

enum _SubmitTab { replay, manual, revert }

/// Modal unificado para envio e edição de resultado de um mapa (SRP & Dumb UI):
/// - Badge do formato (`MD1`/`MD3`/`MD5`) no header do [AppDialog].
/// - Faixa de contexto no topo (`Time A  1 - 0  Time B`), somente leitura na aba
///   `Replay (.dem)` e seletor interativo de vencedor com prévia na aba `Manual / W.O.`.
/// - No modo edição, abre em `Manual / W.O.` pré-preenchido com [existingGame] e
///   disponibiliza ações de reversão no rodapé com confirmação via [AppConfirmDialog].
class GameSubmitResultDialog extends StatefulWidget {
  final MatchSeriesSummaryDto series;
  final int gameNumber;
  final MatchGameSummaryDto? existingGame;
  final bool isEditing;
  final bool replayOnly;
  final List<TournamentTeamDto>? tournamentTeams;

  const GameSubmitResultDialog({
    super.key,
    required this.series,
    required this.gameNumber,
    this.existingGame,
    this.isEditing = false,
    this.replayOnly = false,
    this.tournamentTeams,
  });

  static Future<GameSubmitResultPayload?> show(
    BuildContext context, {
    required MatchSeriesSummaryDto series,
    required int gameNumber,
    MatchGameSummaryDto? existingGame,
    bool isEditing = false,
    bool replayOnly = false,
    List<TournamentTeamDto>? tournamentTeams,
  }) {
    return showDialog<GameSubmitResultPayload>(
      context: context,
      barrierDismissible: true,
      builder: (_) => GameSubmitResultDialog(
        series: series,
        gameNumber: gameNumber,
        existingGame: existingGame,
        isEditing: isEditing,
        replayOnly: replayOnly,
        tournamentTeams: tournamentTeams,
      ),
    );
  }

  @override
  State<GameSubmitResultDialog> createState() => _GameSubmitResultDialogState();
}

class _GameSubmitResultDialogState extends State<GameSubmitResultDialog> {
  final _formKey = GlobalKey<FormState>();

  late _SubmitTab _activeTab;
  late bool _isWalkover;
  late String? _selectedWinnerTeamId;
  late String? _selectedFirstPickTeamId;
  late final TextEditingController _durationController;
  late final TextEditingController _teamAKillsController;
  late final TextEditingController _teamBKillsController;

  bool get _isEditMode =>
      !widget.replayOnly && (widget.isEditing || widget.existingGame != null);
  bool get _canRevert =>
      !widget.replayOnly && _isEditMode && widget.series.games.isNotEmpty;
  bool get _isPreviousGame =>
      _isEditMode && widget.gameNumber < widget.series.games.length;
  bool get _canUndoLastGame =>
      _isEditMode &&
      widget.series.games.length > 1 &&
      widget.gameNumber == widget.series.games.length;

  @override
  void initState() {
    super.initState();
    final game = widget.existingGame;

    _activeTab = widget.replayOnly
        ? _SubmitTab.replay
        : (_isEditMode ? _SubmitTab.manual : _SubmitTab.replay);
    _isWalkover = game?.isWalkover ?? false;

    _selectedWinnerTeamId = (game != null && game.winnerTeamId.isNotEmpty)
        ? game.winnerTeamId
        : widget.series.teamAId;

    _selectedFirstPickTeamId = _isWalkover
        ? null
        : (game != null ? game.firstPickTeamId : widget.series.teamAId);

    final durationSecs = game?.durationSeconds ?? 0;
    final formattedDuration = durationSecs > 0
        ? TournamentInputRules.formatGameDuration(durationSecs)
        : '35:00';

    _durationController = TextEditingController(text: formattedDuration);
    _teamAKillsController = TextEditingController(
      text: game != null ? '${game.teamAKills}' : '0',
    );
    _teamBKillsController = TextEditingController(
      text: game != null ? '${game.teamBKills}' : '0',
    );
  }

  @override
  void dispose() {
    _durationController.dispose();
    _teamAKillsController.dispose();
    _teamBKillsController.dispose();
    super.dispose();
  }

  void _onToggleWalkover(bool value) {
    setState(() {
      _isWalkover = value;
      if (value) {
        _teamAKillsController.text = '0';
        _teamBKillsController.text = '0';
        _durationController.text = '35:00';
        _selectedFirstPickTeamId = null;
      } else {
        _selectedFirstPickTeamId ??= widget.series.teamAId;
      }
    });
  }

  void _onPickReplay() {
    Navigator.of(context).pop(const GameSubmitResultPayload.replay());
  }

  void _onConfirmManualOrWalkover() {
    final effectiveWinnerId = (_isPreviousGame &&
            widget.existingGame != null &&
            widget.existingGame!.winnerTeamId.isNotEmpty)
        ? widget.existingGame!.winnerTeamId
        : _selectedWinnerTeamId;

    if (effectiveWinnerId == null || effectiveWinnerId.isEmpty) {
      AppFeedback.showWarning(
        context,
        message: 'Por favor, selecione a equipe vencedora do mapa.',
      );
      return;
    }

    if (_isWalkover) {
      Navigator.of(context).pop(
        GameSubmitResultPayload.walkover(
          winnerTeamId: effectiveWinnerId,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      AppFeedback.showWarning(
        context,
        message:
            'Por favor, preencha corretamente a duração e os abates das equipes.',
      );
      return;
    }

    final durationSecs =
        TournamentInputRules.parseGameDurationSeconds(_durationController.text);
    if (durationSecs == null || durationSecs <= 0) {
      AppFeedback.showWarning(
        context,
        message: 'Informe uma duração válida (MM:SS ou H:MM:SS, máx. 9:59:59).',
      );
      return;
    }

    final killsA = int.tryParse(_teamAKillsController.text) ?? -1;
    final killsB = int.tryParse(_teamBKillsController.text) ?? -1;
    if (killsA < 0 ||
        killsA > TournamentInputRules.maxGameKills ||
        killsB < 0 ||
        killsB > TournamentInputRules.maxGameKills) {
      AppFeedback.showWarning(
        context,
        message:
            'Os abates de cada equipe devem ficar entre 0 e ${TournamentInputRules.maxGameKills}.',
      );
      return;
    }

    Navigator.of(context).pop(
      GameSubmitResultPayload.manual(
        winnerTeamId: effectiveWinnerId,
        durationSeconds: durationSecs,
        teamAKills: killsA,
        teamBKills: killsB,
        firstPickTeamId: _selectedFirstPickTeamId,
      ),
    );
  }

  Future<void> _onUndoLastGame() async {
    final lastGameNum = widget.series.games.length;
    final confirm = await AppConfirmDialog.show(
      context,
      title: 'Desfazer Último Mapa',
      message:
          'Deseja realmente remover o Game #$lastGameNum desta série? O placar será recalculado e a série será reaberta para novos envios.',
      confirmLabel: 'Desfazer Mapa',
      cancelLabel: 'Voltar',
      isDestructive: true,
    );
    if (confirm && mounted) {
      Navigator.of(context).pop(const GameSubmitResultPayload.undoLastGame());
    }
  }

  Future<void> _onRollbackSeries() async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: 'Reverter Série Completa',
      message:
          'ATENÇÃO: Isso apagará TODOS os mapas registrados desta série e retornará o placar para 0 x 0. Deseja prosseguir com o reset total da série?',
      confirmLabel: 'Reverter Série',
      cancelLabel: 'Cancelar',
      isDestructive: true,
    );
    if (confirm && mounted) {
      Navigator.of(context).pop(const GameSubmitResultPayload.rollbackSeries());
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamAName = widget.series.resolveTeamDisplayName(
      widget.series.teamAId,
      widget.series.displayTeamA,
      tournamentTeams: widget.tournamentTeams,
    );
    final teamBName = widget.series.resolveTeamDisplayName(
      widget.series.teamBId,
      widget.series.displayTeamB,
      tournamentTeams: widget.tournamentTeams,
    );

    return AppDialog(
      title: widget.replayOnly
          ? 'Game #${widget.gameNumber} • Enviar Replay'
          : (_isEditMode
              ? 'Game #${widget.gameNumber} • Editar Resultado'
              : 'Game #${widget.gameNumber} • Enviar Resultado'),
      icon: _isEditMode ? Icons.edit_note_rounded : Icons.sports_esports_rounded,
      maxWidth: 460,
      contentPadding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      titleBadge: AppBadge.pill(
        label: widget.series.mdBadgeLabel,
        customColor: AppColors.dotaGoldLight,
        height: 22,
        fontSize: 10,
      ),
      onClose: () => Navigator.of(context).pop(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.replayOnly) ...[
            _buildModeTabs(),
            const SizedBox(height: 12),
          ],
          GameSeriesContextStrip(
            series: widget.series,
            tournamentTeams: widget.tournamentTeams,
            isSelectable: !widget.replayOnly && _activeTab == _SubmitTab.manual,
            isWinnerLocked: _isPreviousGame,
            selectedWinnerTeamId: _selectedWinnerTeamId,
            originalWinnerTeamId: widget.existingGame?.winnerTeamId,
            onSelectWinner: (id) {
              if (_isPreviousGame) return;
              setState(() => _selectedWinnerTeamId = id);
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 336,
            child: widget.replayOnly
                ? GameSubmitReplaySection(
                    isEditing: false,
                    onPickReplay: _onPickReplay,
                  )
                : IndexedStack(
                    index: _activeTab == _SubmitTab.replay
                        ? 0
                        : (_activeTab == _SubmitTab.manual || !_canRevert
                            ? 1
                            : 2),
                    children: [
                      GameSubmitReplaySection(
                        isEditing: _isEditMode,
                        onPickReplay: _onPickReplay,
                      ),
                      GameSubmitManualSection(
                        series: widget.series,
                        formKey: _formKey,
                        selectedFirstPickTeamId: _selectedFirstPickTeamId,
                        isWalkover: _isWalkover,
                        isEditing: _isEditMode,
                        teamAName: teamAName,
                        teamBName: teamBName,
                        durationController: _durationController,
                        teamAKillsController: _teamAKillsController,
                        teamBKillsController: _teamBKillsController,
                        onSelectFirstPick: (id) =>
                            setState(() => _selectedFirstPickTeamId = id),
                        onToggleWalkover: _onToggleWalkover,
                        onCancel: () => Navigator.of(context).pop(),
                        onConfirm: _onConfirmManualOrWalkover,
                      ),
                      if (_canRevert)
                        GameSubmitRevertSection(
                          lastGameNumber: widget.series.games.length,
                          showUndoLastGame: _canUndoLastGame,
                          onUndoLastGame: _onUndoLastGame,
                          onRollbackSeries: _onRollbackSeries,
                          onCancel: () => Navigator.of(context).pop(),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.7),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              tab: _SubmitTab.replay,
              label: 'Replay (.dem)',
              icon: Icons.upload_file_rounded,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              tab: _SubmitTab.manual,
              label: 'Manual / W.O.',
              icon: Icons.edit_note_rounded,
            ),
          ),
          if (_canRevert) ...[
            const SizedBox(width: 4),
            Expanded(
              child: _buildTabButton(
                tab: _SubmitTab.revert,
                label: 'Reverter',
                icon: Icons.restart_alt_rounded,
                activeColor: AppColors.feedbackError,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required _SubmitTab tab,
    required String label,
    required IconData icon,
    Color activeColor = AppColors.primaryNeon,
  }) {
    final isSelected = _activeTab == tab;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _activeTab = tab),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.65)
                  : Colors.transparent,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: _canRevert ? 14 : 15,
                color: isSelected ? activeColor : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: AppText.label.copyWith(
                    fontSize: _canRevert ? 10.5 : 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: 0.4,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
