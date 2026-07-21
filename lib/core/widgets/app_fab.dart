import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';

/// Variants for [AppFab].
enum AppFabVariant {
  /// Standard 56×56 circular FAB.
  normal,

  /// Extended FAB with label — 52dp height, full-width capable.
  extended,

  /// Mini FAB — 40×40 circular.
  mini,
}

/// Premium animated floating action button.
///
/// Automatically plays a scale+opacity entry animation when first
/// rendered.
///
/// Usage:
/// ```dart
/// AppFab(
///   icon: Icon(Icons.add),
///   onPressed: _createSurvey,
/// )
///
/// AppFab(
///   variant: AppFabVariant.extended,
///   icon: Icon(Icons.add),
///   label: 'New Survey',
///   onPressed: _create,
/// )
/// ```
class AppFab extends StatefulWidget {
  const AppFab({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppFabVariant.normal,
    this.label,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final AppFabVariant variant;
  final String? label;
  final String? tooltip;

  @override
  State<AppFab> createState() => _AppFabState();
}

class _AppFabState extends State<AppFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppAnimations.medium,
    );
    _scaleAnim = CurvedAnimation(
      parent: _ctrl,
      curve: AppAnimations.spring,
    );
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: AppAnimations.easeOut),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Opacity(
        opacity: _opacityAnim.value,
        child: Transform.scale(scale: _scaleAnim.value, child: child),
      ),
      child: switch (widget.variant) {
        AppFabVariant.normal => FloatingActionButton(
            onPressed: widget.onPressed,
            tooltip: widget.tooltip,
            child: widget.icon,
          ),
        AppFabVariant.extended => FloatingActionButton.extended(
            onPressed: widget.onPressed,
            tooltip: widget.tooltip,
            icon: widget.icon,
            label: Text(widget.label ?? ''),
          ),
        AppFabVariant.mini => FloatingActionButton.small(
            onPressed: widget.onPressed,
            tooltip: widget.tooltip,
            child: widget.icon,
          ),
      },
    );
  }
}
