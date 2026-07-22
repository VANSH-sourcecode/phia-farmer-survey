import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';

/// Wraps a child widget with a fade + slide-up entry animation.
///
/// Use [index] to stagger multiple items — each subsequent item delays
/// by 60 ms so they animate in sequence.
///
/// Usage:
/// ```dart
/// AnimatedEntry(
///   index: 0,
///   child: MyWidget(),
/// )
/// ```
class AnimatedEntry extends StatefulWidget {
  final Widget child;
  final int index;

  const AnimatedEntry({
    super.key,
    required this.child,
    this.index = 0,
  });

  @override
  State<AnimatedEntry> createState() => _AnimatedEntryState();
}

class _AnimatedEntryState extends State<AnimatedEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppAnimations.medium,
    );
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _slide = Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    Future.delayed(Duration(milliseconds: widget.index * 60), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
