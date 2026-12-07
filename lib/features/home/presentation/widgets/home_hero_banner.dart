import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/models/login_response.dart';

/// Bloco editorial alinhado à esquerda exibido sobre a arte oficial do Tsurus
/// na Página de Início, sem caixa de fundo.
class HomeHeroBanner extends StatelessWidget {
  const HomeHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 680;
    final textShadow = [
      Shadow(
        color: Colors.black.withValues(alpha: 0.75),
        blurRadius: 12,
        offset: const Offset(0, 2),
      ),
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TsurusBrandTitle(
            fontSize: isMobile ? 32 : 48,
            letterSpacing: 1.8,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 14),

          ValueListenableBuilder<LoginResponse?>(
            valueListenable: TokenStorage.profileNotifier,
            builder: (context, profile, _) {
              final hasName =
                  profile != null && profile.greetingName.isNotEmpty;
              final baseStyle = AppText.h3.copyWith(
                fontSize: isMobile ? 19 : 24,
                color: AppColors.onBackground,
                shadows: textShadow,
              );

              return Text.rich(
                textAlign: TextAlign.start,
                TextSpan(
                  style: baseStyle,
                  children: hasName
                      ? [
                          const TextSpan(text: 'Bem-vindo, '),
                          TextSpan(
                            text: profile.greetingName,
                            style: baseStyle.copyWith(
                              color: AppColors.dotaGoldLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: '!'),
                        ]
                      : [
                          const TextSpan(text: 'Bem-vindo à '),
                          TextSpan(
                            text: 'Tsurus',
                            style: baseStyle.copyWith(
                              color: AppColors.dotaGoldLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: '!'),
                        ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.primaryNeon,
                        AppColors.dotaGold,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'A plataforma de torneios do Grupo Tsurus — o espaço criado para confraternizar com os amigos, disputar nossos campeonatos de Dota 2 e unir a galera para fazer a nossa comunidade crescer cada vez mais.',
                    textAlign: TextAlign.start,
                    style: AppText.body.copyWith(
                      fontSize: isMobile ? 13.5 : 15.0,
                      color: AppColors.onBackground.withValues(alpha: 0.92),
                      height: 1.55,
                      shadows: textShadow,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
