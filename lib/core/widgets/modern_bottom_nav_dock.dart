import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_sizes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';

class ModernNavBarItemData {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
  final bool showLiveDot;
  final VoidCallback onTap;

  const ModernNavBarItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.onTap,
    this.badgeCount = 0,
    this.showLiveDot = false,
  });
}

/// Modern floating capsule bottom navigation dock with cross-route sliding
/// pill indicator, tactile press spring, icon pop, and animated badges.
class ModernBottomNavDock extends StatefulWidget {
  final String dockId;
  final int activeSlot;
  final List<ModernNavBarItemData> items;

  const ModernBottomNavDock({
    super.key,
    required this.dockId,
    required this.activeSlot,
    required this.items,
  });

  @override
  State<ModernBottomNavDock> createState() => _ModernBottomNavDockState();
}

class _ModernBottomNavDockState extends State<ModernBottomNavDock> {
  static final Map<String, int> _lastSlotByDock = {};

  late int _animatedSlot;

  @override
  void initState() {
    super.initState();
    final clampedTarget = widget.activeSlot.clamp(0, widget.items.length - 1);
    final previous = _lastSlotByDock[widget.dockId];

    if (previous != null &&
        previous != clampedTarget &&
        previous >= 0 &&
        previous < widget.items.length) {
      // Start at previous tab on first frame, then glide to the new active tab
      _animatedSlot = previous;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _animatedSlot = clampedTarget;
        });
      });
    } else {
      _animatedSlot = clampedTarget;
    }

    _lastSlotByDock[widget.dockId] = clampedTarget;
  }

  @override
  void didUpdateWidget(covariant ModernBottomNavDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    final clampedTarget = widget.activeSlot.clamp(0, widget.items.length - 1);
    if (_animatedSlot != clampedTarget) {
      setState(() {
        _animatedSlot = clampedTarget;
      });
    }
    _lastSlotByDock[widget.dockId] = clampedTarget;
  }

  Alignment _slotAlignment(int slot, int count) {
    if (count <= 1) return Alignment.center;
    final x = -1.0 + (2.0 * slot / (count - 1));
    return Alignment(x, 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final count = widget.items.length;
    final targetSlot = widget.activeSlot.clamp(0, count - 1);

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p12,
            AppSizes.p4,
            AppSizes.p12,
            AppSizes.p10,
          ),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.mobileShellMaxWidth,
              ),
              child: Container(
                height: 66.0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p6,
                  vertical: AppSizes.p6,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radius24),
                  border: Border.all(
                    color: isDark
                        ? colors.border.withValues(alpha: 0.9)
                        : colors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.36)
                          : AppColors.slate800.withValues(alpha: 0.08),
                      blurRadius: 22,
                      spreadRadius: 0,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: colors.primary.withValues(
                        alpha: isDark ? 0.08 : 0.05,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pillWidth = constraints.maxWidth / count;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Smooth gliding capsule highlight behind active tab
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          alignment: _slotAlignment(_animatedSlot, count),
                          child: Container(
                            width: pillWidth,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  colors.primarySoftBg,
                                  colors.primarySoftBg.withValues(
                                    alpha: isDark ? 0.72 : 0.65,
                                  ),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18.0),
                              border: Border.all(
                                color: colors.primarySoftBorder.withValues(
                                  alpha: isDark ? 0.85 : 0.95,
                                ),
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 20.0,
                                height: 3.0,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(AppSizes.radiusFull),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Interactive tab items
                        Row(
                          children: List.generate(count, (index) {
                            return Expanded(
                              child: _DockTabButton(
                                item: widget.items[index],
                                isActive: index == targetSlot,
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockTabButton extends StatefulWidget {
  final ModernNavBarItemData item;
  final bool isActive;

  const _DockTabButton({
    required this.item,
    required this.isActive,
  });

  @override
  State<_DockTabButton> createState() => _DockTabButtonState();
}

class _DockTabButtonState extends State<_DockTabButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (!_isPressed) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapEnd() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  void _handleTap() {
    _handleTapEnd();
    HapticFeedback.selectionClick();
    widget.item.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isActive = widget.isActive;
    final item = widget.item;

    final activeColor = colors.primary;
    final activeLabelColor = colors.primaryText;
    final inactiveIconColor = colors.textSecondary;
    final inactiveLabelColor = colors.textSecondary;

    final targetScale = _isPressed ? 0.90 : 1.0;

    return Semantics(
      selected: isActive,
      button: true,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: (_) => _handleTapEnd(),
        onTapCancel: _handleTapEnd,
        onTap: _handleTap,
        child: AnimatedScale(
          scale: targetScale,
          duration: Duration(milliseconds: _isPressed ? 100 : 220),
          curve: _isPressed ? Curves.easeOut : Curves.easeOutBack,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSlide(
                  offset: isActive ? const Offset(0, -0.04) : Offset.zero,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      AnimatedScale(
                        scale: isActive ? 1.10 : 1.0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            key: ValueKey<bool>(isActive),
                            size: 22.0,
                            color: isActive ? activeColor : inactiveIconColor,
                          ),
                        ),
                      ),
                      if (item.badgeCount > 0)
                        Positioned(
                          top: -5,
                          right: -10,
                          child: AnimatedScale(
                            scale: 1.0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutBack,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 17.0,
                                minHeight: 17.0,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                                border: Border.all(
                                  color: colors.surface,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                item.badgeCount > 99
                                    ? '99+'
                                    : item.badgeCount.toString(),
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.white,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        )
                      else if (item.showLiveDot)
                        Positioned(
                          top: -2,
                          right: -4,
                          child: Container(
                            width: 7.5,
                            height: 7.5,
                            decoration: BoxDecoration(
                              color: AppColors.primaryAccent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.surface,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3.0),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    style: TextStyle(
                      fontSize: AppSizes.fontXXS,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      letterSpacing: isActive ? 0.15 : 0.0,
                      color: isActive ? activeLabelColor : inactiveLabelColor,
                    ),
                    child: Text(
                      item.label,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
