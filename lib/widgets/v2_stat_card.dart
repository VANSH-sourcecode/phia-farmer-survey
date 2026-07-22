import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_animations.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2StatCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const V2StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<V2StatCard> createState() => _V2StatCardState();
}

class _V2StatCardState extends State<V2StatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late String _previousValue;

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    _controller = AnimationController(
      vsync: this,
      duration: V2AppAnimations.medium,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void didUpdateWidget(V2StatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _previousValue = oldWidget.value;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allLg,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: V2AppRadius.allLg,
          child: Padding(
            padding: V2AppSpacing.allMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(widget.icon, color: widget.color, size: 28),
                const Spacer(),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    final intValue = int.tryParse(widget.value) ?? 0;
                    final prevValue = int.tryParse(_previousValue) ?? 0;
                    final animatedValue =
                        (prevValue + (intValue - prevValue) * _animation.value)
                            .round();

                    return Text(
                      '$animatedValue',
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    );
                  },
                ),
                const SizedBox(height: V2AppSpacing.xs),
                Text(
                  widget.label,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
