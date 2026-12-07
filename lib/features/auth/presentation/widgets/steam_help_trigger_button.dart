import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import 'steam_help_dialog.dart';

/// Botão inline discreto ("? Como encontrar?") em Ouro Aegis para abrir o
/// guia visual de localização da URL do perfil Steam.
class SteamHelpTriggerButton extends StatelessWidget {
  const SteamHelpTriggerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => unawaited(SteamHelpDialog.show(context)),
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.help_outline_rounded,
                size: 14,
                color: AppColors.dotaGold,
              ),
              const SizedBox(width: 4),
              Text(
                'Como encontrar?',
                style: AppText.caption.copyWith(
                  color: AppColors.dotaGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
