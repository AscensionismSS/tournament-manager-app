import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// Fundo temático das telas de autenticação (login e registro por convite).
/// Limita a largura da arte em 1920px com vinheta lateral suave para Ultrawide.
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isUltrawide = constraints.maxWidth > 1920;

        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.background),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1920),
                child: SizedBox.expand(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/auth_background.png',
                        fit: BoxFit.cover,
                        cacheWidth: 1600,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                      ColoredBox(
                        color: AppColors.background.withValues(alpha: 0.30),
                      ),
                      if (isUltrawide)
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                AppColors.background,
                                Colors.transparent,
                                Colors.transparent,
                                AppColors.background,
                              ],
                              stops: [0.0, 0.12, 0.88, 1.0],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            child,
          ],
        );
      },
    );
  }
}
