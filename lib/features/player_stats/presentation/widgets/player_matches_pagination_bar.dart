import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/theme.dart';

/// Barra de paginação numérica do histórico de partidas do jogador.
class PlayerMatchesPaginationBar extends StatefulWidget {
  final int page;
  final int totalPages;
  final int itemsCount;
  final int totalCount;
  final bool isLoading;
  final ValueChanged<int> onPageChanged;

  const PlayerMatchesPaginationBar({
    super.key,
    required this.page,
    required this.totalPages,
    required this.itemsCount,
    required this.totalCount,
    required this.isLoading,
    required this.onPageChanged,
  });

  @override
  State<PlayerMatchesPaginationBar> createState() =>
      _PlayerMatchesPaginationBarState();
}

class _PlayerMatchesPaginationBarState
    extends State<PlayerMatchesPaginationBar> {
  late final TextEditingController _pageInputController;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _pageInputController = TextEditingController(text: '${widget.page}');
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant PlayerMatchesPaginationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page && !_focusNode.hasFocus) {
      _pageInputController.text = '${widget.page}';
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _pageInputController.text.trim().isEmpty) {
      _pageInputController.text = '${widget.page}';
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _focusNode.removeListener(_onFocusChange);
    _pageInputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  int get _effectiveCurrentPage {
    final parsed = int.tryParse(_pageInputController.text.trim());
    if (parsed != null && parsed >= 1 && parsed <= widget.totalPages) {
      return parsed;
    }
    return widget.page;
  }

  void _onPageTextChanged(String raw) {
    _debounceTimer?.cancel();
    final trimmed = raw.trim();
    if (trimmed.isEmpty || widget.totalPages <= 1) return;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > widget.totalPages) return;
    if (parsed == widget.page) return;

    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted && parsed != widget.page) {
        widget.onPageChanged(parsed);
      }
    });
  }

  void _stepPage(int delta) {
    _debounceTimer?.cancel();
    final base = _effectiveCurrentPage;
    final target = (base + delta).clamp(1, widget.totalPages);
    if (target != widget.page) {
      _pageInputController.text = '$target';
      widget.onPageChanged(target);
    }
  }

  TextInputFormatter _rangeFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final text = newValue.text;
      if (text.isEmpty) return newValue;
      final parsed = int.tryParse(text);
      if (parsed == null || parsed < 1 || parsed > widget.totalPages) {
        return oldValue;
      }
      return newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPrev = !widget.isLoading && widget.page > 1;
    final canNext = !widget.isLoading && widget.page < widget.totalPages;
    final canJump = widget.totalPages > 1 && !widget.isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.canvasSurface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(
            'Mostrando ${widget.itemsCount} de ${widget.totalCount}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _PageNavButton(
                label: 'Anterior',
                icon: Icons.chevron_left_rounded,
                iconLeading: true,
                enabled: canPrev,
                onTap: () => _stepPage(-1),
              ),
              const SizedBox(width: 10),
              const Text(
                'Página',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 48,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: canJump
                      ? AppColors.surfaceHighlight.withValues(alpha: 0.75)
                      : AppColors.surface.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _focusNode.hasFocus && canJump
                        ? AppColors.dotaGoldLight
                        : canJump
                            ? AppColors.dotaGold.withValues(alpha: 0.75)
                            : AppColors.border.withValues(alpha: 0.35),
                    width: _focusNode.hasFocus && canJump ? 1.6 : 1.2,
                  ),
                ),
                child: TextField(
                  controller: _pageInputController,
                  focusNode: _focusNode,
                  enabled: canJump,
                  readOnly: !canJump,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _rangeFormatter(),
                  ],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: canJump
                        ? AppColors.textPrimary
                        : AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  decoration: const InputDecoration(
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: _onPageTextChanged,
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  'de ${widget.totalPages}',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              _PageNavButton(
                label: 'Próxima',
                icon: Icons.chevron_right_rounded,
                iconLeading: false,
                enabled: canNext,
                onTap: () => _stepPage(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageNavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconLeading;
  final bool enabled;
  final VoidCallback onTap;

  const _PageNavButton({
    required this.label,
    required this.icon,
    required this.iconLeading,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary.withValues(alpha: 0.35);
    final iconColor = enabled
        ? AppColors.dotaGold
        : AppColors.textSecondary.withValues(alpha: 0.35);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.surfaceHighlight.withValues(alpha: 0.65)
              : AppColors.surface.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? AppColors.dotaGold.withValues(alpha: 0.6)
                : AppColors.border.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconLeading) ...[
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
            if (!iconLeading) ...[
              const SizedBox(width: 4),
              Icon(icon, size: 16, color: iconColor),
            ],
          ],
        ),
      ),
    );
  }
}
