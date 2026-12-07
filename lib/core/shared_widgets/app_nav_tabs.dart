import 'package:flutter/material.dart';
import '../feedback/feedback.dart';
import '../theme/theme.dart';
import 'app_blocked_action.dart';
import 'app_select_box.dart';

/// Modelo de item para [AppNavTabBar] (SRP).
class AppNavTabData<T> {
  final T value;
  final String label;
  final IconData icon;
  final int? count;
  final String? blockedReason;
  final bool isLive;

  const AppNavTabData({
    required this.value,
    required this.label,
    required this.icon,
    this.count,
    this.blockedReason,
    this.isLive = false,
  });

  bool get isBlocked =>
      blockedReason != null && blockedReason!.trim().isNotEmpty;
}

/// Barra de abas responsiva compartilhada do Design System (SRP).
/// - Mobile (`< compactBreakpoint`): [AppSelectBox] em largura total (`46px`).
/// - Desktop (`>= compactBreakpoint`): Barra dock minimalista de ponta a ponta
///   com curvatura padrão do projeto (`10px`), item ativo em pill elevado e
///   suporte a contador e indicador `isLive`.
class AppNavTabBar<T> extends StatelessWidget {
  final List<AppNavTabData<T>> tabs;
  final T selectedValue;
  final ValueChanged<T> onSelect;
  final double compactBreakpoint;
  final IconData compactPrefixIcon;
  final void Function(AppNavTabData<T> tab)? onBlockedTap;

  const AppNavTabBar({
    super.key,
    required this.tabs,
    required this.selectedValue,
    required this.onSelect,
    this.compactBreakpoint = 680,
    this.compactPrefixIcon = Icons.tab_rounded,
    this.onBlockedTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < compactBreakpoint;

        if (isCompact) {
          return AppSelectBox<T>(
            value: selectedValue,
            isHighlighted: true,
            prefixIcon: compactPrefixIcon,
            options: tabs
                .map(
                  (tab) => AppSelectOption<T>(
                    value: tab.value,
                    label: _compactOptionLabel(tab),
                    icon: tab.icon,
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              final tapped = tabs.firstWhere((t) => t.value == value);
              if (tapped.isBlocked) {
                if (onBlockedTap != null) {
                  onBlockedTap!(tapped);
                } else {
                  AppFeedback.showInfo(
                    context,
                    message: tapped.blockedReason!,
                  );
                }
                return;
              }
              onSelect(value);
            },
            height: 46,
            width: double.infinity,
            accentColor: AppColors.primaryNeon,
            showSelectedIcon: true,
          );
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.canvasSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.65),
              width: 1.0,
            ),
          ),
          child: Focus(
            canRequestFocus: false,
            descendantsAreFocusable: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    AppNavTabItem(
                      label: tabs[i].label,
                      icon: tabs[i].icon,
                      count: tabs[i].count,
                      isSelected: selectedValue == tabs[i].value,
                      blockedReason: tabs[i].blockedReason,
                      isLive: tabs[i].isLive,
                      onTap: () => onSelect(tabs[i].value),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _compactOptionLabel(AppNavTabData<T> tab) {
    final base = tab.label.toUpperCase();
    final withCount = tab.count != null ? '$base (${tab.count})' : base;
    if (tab.isBlocked) return '$withCount (BLOQUEADO)';
    if (tab.isLive) return '$withCount • AO VIVO';
    return withCount;
  }
}

/// Item individual de aba em estilo dock minimalista com pill elevado na seleção (SRP).
class AppNavTabItem extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final int? count;
  final String? blockedReason;
  final bool isLive;

  const AppNavTabItem({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.count,
    this.blockedReason,
    this.isLive = false,
  });

  @override
  State<AppNavTabItem> createState() => _AppNavTabItemState();
}

class _AppNavTabItemState extends State<AppNavTabItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isBlocked =
        widget.blockedReason != null && widget.blockedReason!.trim().isNotEmpty;
    final bool isSelected = widget.isSelected && !isBlocked;
    final bool isLive = widget.isLive && !isBlocked;
    const Color accent = AppColors.primaryNeon;

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;
    final Color textColor;

    if (isBlocked) {
      bgColor = Colors.transparent;
      borderColor = Colors.transparent;
      iconColor = AppColors.textSecondary.withValues(alpha: 0.42);
      textColor = AppColors.textSecondary.withValues(alpha: 0.45);
    } else if (isSelected) {
      bgColor = AppColors.primary.withValues(alpha: 0.16);
      borderColor = AppColors.primaryNeon.withValues(alpha: 0.65);
      iconColor = accent;
      textColor = Colors.white;
    } else if (_isHovered) {
      bgColor = Colors.white.withValues(alpha: 0.05);
      borderColor = Colors.transparent;
      iconColor = isLive ? accent : Colors.white;
      textColor = Colors.white;
    } else if (isLive) {
      bgColor = Colors.transparent;
      borderColor = Colors.transparent;
      iconColor = accent;
      textColor = AppColors.textSecondary.withValues(alpha: 0.90);
    } else {
      bgColor = Colors.transparent;
      borderColor = Colors.transparent;
      iconColor = AppColors.textSecondary.withValues(alpha: 0.85);
      textColor = AppColors.textSecondary.withValues(alpha: 0.90);
    }

    return MouseRegion(
      onEnter: isBlocked ? null : (_) => setState(() => _isHovered = true),
      onExit: isBlocked ? null : (_) => setState(() => _isHovered = false),
      cursor: isBlocked ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: isBlocked ? null : widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 15,
                color: iconColor,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label.toUpperCase(),
                style: AppText.label.copyWith(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: 0.6,
                  color: textColor,
                ),
              ),
              if (widget.count != null) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accent.withValues(alpha: 0.22)
                        : AppColors.surfaceHighlight.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.count}',
                    style: AppText.badgeText(
                      fontSize: 11,
                      color: isSelected ? accent : AppColors.textSecondary,
                    ).copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
              if (isLive) ...[
                const SizedBox(width: 7),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.75),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ],
              if (isBlocked) ...[
                const SizedBox(width: 6),
                AppBlockedInfoIcon(message: widget.blockedReason!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
