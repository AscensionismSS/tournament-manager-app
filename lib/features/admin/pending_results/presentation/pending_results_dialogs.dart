import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/utils/auth_input_rules.dart';
import '../controllers/admin_pending_results_controller.dart';
import '../models/pending_replay_submission_dto.dart';

/// Diálogos de aprovação e recusa de replays enviados por capitães (SRP & Dumb UI).
class PendingResultsDialogs {
  PendingResultsDialogs._();

  static Future<void> approve(
    BuildContext context,
    AdminPendingResultsController controller,
    PendingReplaySubmissionDto item,
  ) async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: 'APROVAR RESULTADO',
      message:
          'Confirmar a aprovação oficial do ${item.gameLabel} (${item.matchupLabel}) no torneio "${item.tournamentName}"?\n\nVencedor: ${item.winnerTeamName} (${item.killsScoreLabel} • ${item.formattedDuration}).',
      confirmLabel: 'APROVAR RESULTADO',
      cancelLabel: 'CANCELAR',
      icon: Icons.fact_check_rounded,
    );

    if (!confirm || !context.mounted) return;

    final error = await controller.approveSubmission(item.id);
    if (!context.mounted) return;

    if (error == null) {
      AppFeedback.showSuccess(
        context,
        message:
            'Resultado de ${item.matchupLabel} (${item.gameLabel}) aprovado e aplicado oficialmente!',
      );
    } else {
      AppFeedback.showError(context, message: error);
    }
  }

  static Future<void> reject(
    BuildContext context,
    AdminPendingResultsController controller,
    PendingReplaySubmissionDto item,
  ) async {
    final reason = await AppPromptDialog.show(
      context,
      title: 'RECUSAR RESULTADO',
      message:
          'Deseja recusar o replay enviado para ${item.matchupLabel} (${item.gameLabel})? O mapa será liberado para novo envio pelo capitão. Se desejar, informe o motivo:',
      hintText: 'Ex: Replay de partida incorreta ou lobby inválido',
      confirmLabel: 'RECUSAR REPLAY',
      cancelLabel: 'CANCELAR',
      isDestructive: true,
      isRequired: false,
      icon: Icons.cancel_outlined,
      validator: AuthInputRules.validateSafeReason,
    );

    if (reason == null || !context.mounted) return;

    final error = await controller.rejectSubmission(item.id, reason: reason);
    if (!context.mounted) return;

    if (error == null) {
      AppFeedback.showSuccess(
        context,
        message:
            'Submissão de ${item.matchupLabel} (${item.gameLabel}) recusada. O jogo foi liberado para novo envio.',
      );
    } else {
      AppFeedback.showError(context, message: error);
    }
  }
}
