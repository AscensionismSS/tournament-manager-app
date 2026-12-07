import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/shared_widgets.dart';
import '../../../../core/theme/theme.dart';

class _SteamHelpStep {
  final String number;
  final String tabLabel;
  final String title;
  final String description;
  final String imageAsset;
  final double aspectRatio;
  final Offset highlightCenter;
  final Size highlightSize;

  const _SteamHelpStep({
    required this.number,
    required this.tabLabel,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.aspectRatio,
    required this.highlightCenter,
    required this.highlightSize,
  });
}

/// Modal explicativo passo a passo com capturas reais da Steam, destaque visual
/// no botão exato e suporte a zoom/arraste para auxiliar o usuário a copiar o link.
class SteamHelpDialog extends StatefulWidget {
  const SteamHelpDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.80),
      builder: (context) => const SteamHelpDialog(),
    );
  }

  @override
  State<SteamHelpDialog> createState() => _SteamHelpDialogState();
}

class _SteamHelpDialogState extends State<SteamHelpDialog> {
  static const double _focusedZoom = 2.15;
  static const double _minZoom = 1.0;
  static const double _maxZoom = 4.0;

  static const List<_SteamHelpStep> _steps = [
    _SteamHelpStep(
      number: '1',
      tabLabel: '1. Abrir Perfil',
      title: 'Acesse seu perfil na Steam',
      description:
          'Abra a Steam no PC, passe o mouse sobre o seu nick no menu superior e clique em "Perfil" (ou "Profile").',
      imageAsset: 'assets/images/steam_help_step1.png',
      aspectRatio: 1919 / 1029,
      highlightCenter: Offset(0.223, 0.111),
      highlightSize: Size(0.070, 0.048),
    ),
    _SteamHelpStep(
      number: '2',
      tabLabel: '2. Copiar URL',
      title: 'Copie a URL da página',
      description:
          'No seu perfil, clique com o botão direito em qualquer espaço vazio da página e selecione "Copiar URL da página" (ou "Copy Page URL"). Depois cole aqui e clique em VERIFICAR.',
      imageAsset: 'assets/images/steam_help_step2.png',
      aspectRatio: 1919 / 1036,
      highlightCenter: Offset(0.246, 0.312),
      highlightSize: Size(0.080, 0.050),
    ),
  ];

  final TransformationController _transformationController =
      TransformationController();

  int _currentStep = 0;
  Size? _viewportSize;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _applyFocusedZoom(int stepIndex, Size viewportSize) {
    final step = _steps[stepIndex];
    final w = viewportSize.width;
    final h = viewportSize.height;
    final fx = step.highlightCenter.dx * w;
    final fy = step.highlightCenter.dy * h;
    const s = _focusedZoom;

    final tx = (w / 2 - s * fx).clamp(-(s - 1) * w, 0.0);
    final ty = (h / 2 - s * fy).clamp(-(s - 1) * h, 0.0);

    _transformationController.value = Matrix4.diagonal3Values(s, s, 1.0)
      ..setTranslationRaw(tx, ty, 0.0);
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _focusHighlight() {
    final size = _viewportSize;
    if (size != null) {
      _applyFocusedZoom(_currentStep, size);
    }
  }

  void _adjustZoom(double delta) {
    final size = _viewportSize;
    if (size == null) return;

    final currentMatrix = _transformationController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    final nextScale = (currentScale + delta).clamp(_minZoom, _maxZoom);
    if ((nextScale - currentScale).abs() < 0.01) return;

    final step = _steps[_currentStep];
    final w = size.width;
    final h = size.height;
    final fx = step.highlightCenter.dx * w;
    final fy = step.highlightCenter.dy * h;

    final tx = (w / 2 - nextScale * fx).clamp(-(nextScale - 1) * w, 0.0);
    final ty = (h / 2 - nextScale * fy).clamp(-(nextScale - 1) * h, 0.0);

    _transformationController.value =
        Matrix4.diagonal3Values(nextScale, nextScale, 1.0)
          ..setTranslationRaw(tx, ty, 0.0);
  }

  void _selectStep(int index) {
    if (_currentStep == index) return;
    setState(() {
      _currentStep = index;
    });
    _resetZoom();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      _selectStep(_currentStep + 1);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _selectStep(_currentStep - 1);
    }
  }

  void _closeDialog() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];

    return AppDialog(
      title: 'COMO ENCONTRAR SEU LINK STEAM',
      icon: Icons.help_outline_rounded,
      iconColor: AppColors.dotaGold,
      maxWidth: 680,
      onClose: _closeDialog,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seletor clicável de passos no topo
          Row(
            children: [
              for (int i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _StepSelectorPill(
                    label: _steps[i].tabLabel,
                    isActive: i == _currentStep,
                    onTap: () => _selectStep(i),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Cabeçalho e descrição do passo atual
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dotaGold.withValues(alpha: 0.16),
                  border: Border.all(
                    color: AppColors.dotaGold.withValues(alpha: 0.7),
                    width: 1.0,
                  ),
                ),
                child: Text(
                  step.number,
                  style: AppText.badgeText(
                    color: AppColors.dotaGoldLight,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  step.title,
                  style: AppText.h4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.description,
            style: AppText.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),

          // Área interativa da imagem (Zoom + Arraste + Destaque Vermelho no botão)
          _SteamInteractivePreview(
            step: step,
            controller: _transformationController,
            onViewportMeasured: (size) {
              _viewportSize = size;
            },
            onZoomIn: () => _adjustZoom(0.6),
            onZoomOut: () => _adjustZoom(-0.6),
            onFocus: _focusHighlight,
            onResetZoom: _resetZoom,
          ),
          const SizedBox(height: 14),

          // Callout informativo sobre formatos aceitos
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceHighlight.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.border,
                width: 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.dotaGold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Formatos aceitos: link completo (steamcommunity.com/id/... ou steamcommunity.com/profiles/...) ou apenas o seu SteamID64.',
                    style: AppText.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: _currentStep == 0
          ? [
              AppCancelButton(
                height: 46,
                label: 'FECHAR',
                onPressed: _closeDialog,
              ),
              AppButton.primary(
                text: 'PRÓXIMO PASSO',
                size: AppButtonSize.medium,
                isFullWidth: true,
                reserveLeadingSlot: false,
                customColor: AppColors.primaryNeon,
                onPressed: _nextStep,
              ),
            ]
          : [
              AppButton.outline(
                text: 'PASSO ANTERIOR',
                size: AppButtonSize.medium,
                isFullWidth: true,
                reserveLeadingSlot: false,
                customColor: AppColors.dotaGold,
                onPressed: _previousStep,
              ),
              AppButton.primary(
                text: 'ENTENDI',
                size: AppButtonSize.medium,
                isFullWidth: true,
                reserveLeadingSlot: false,
                customColor: AppColors.primaryNeon,
                onPressed: _closeDialog,
              ),
            ],
    );
  }
}

class _SteamInteractivePreview extends StatelessWidget {
  final _SteamHelpStep step;
  final TransformationController controller;
  final ValueChanged<Size> onViewportMeasured;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFocus;
  final VoidCallback onResetZoom;

  const _SteamInteractivePreview({
    required this.step,
    required this.controller,
    required this.onViewportMeasured,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFocus,
    required this.onResetZoom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: step.aspectRatio,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                onViewportMeasured(Size(width, height));

                final ringWidth = width * step.highlightSize.width;
                final ringHeight = height * step.highlightSize.height;
                final ringLeft =
                    (width * step.highlightCenter.dx) - ringWidth / 2;
                final ringTop =
                    (height * step.highlightCenter.dy) - ringHeight / 2;

                return InteractiveViewer(
                  transformationController: controller,
                  minScale: 1.0,
                  maxScale: 4.0,
                  panEnabled: true,
                  scaleEnabled: true,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            step.imageAsset,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        Positioned(
                          left: ringLeft,
                          top: ringTop,
                          width: ringWidth,
                          height: ringHeight,
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(ringHeight),
                                border: Border.all(
                                  color: AppColors.primaryNeon,
                                  width: 2.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Barra inferior de controles fora da imagem (nunca tampa o conteúdo)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.7),
              border: Border(
                top: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.8),
                  width: 1.0,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.open_with_rounded,
                  size: 13,
                  color: AppColors.dotaGold,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Arraste ou use o scroll para dar zoom',
                    style: AppText.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppIconButton(
                  icon: Icons.zoom_out_rounded,
                  size: AppIconButtonSize.compact,
                  tooltip: 'Diminuir zoom',
                  onPressed: onZoomOut,
                ),
                const SizedBox(width: 2),
                AppIconButton(
                  icon: Icons.zoom_in_rounded,
                  size: AppIconButtonSize.compact,
                  tooltip: 'Aumentar zoom',
                  onPressed: onZoomIn,
                ),
                const SizedBox(width: 4),
                _ZoomActionChip(
                  label: 'Focar',
                  onTap: onFocus,
                ),
                const SizedBox(width: 4),
                _ZoomActionChip(
                  label: '1x',
                  onTap: onResetZoom,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomActionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ZoomActionChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          child: Text(
            label,
            style: AppText.caption.copyWith(
              color: AppColors.dotaGoldLight,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepSelectorPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _StepSelectorPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive
          ? AppColors.dotaGold.withValues(alpha: 0.16)
          : AppColors.surfaceHighlight,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive ? AppColors.dotaGold : AppColors.border,
              width: 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.label.copyWith(
              color:
                  isActive ? AppColors.dotaGoldLight : AppColors.textSecondary,
              fontSize: 12.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
