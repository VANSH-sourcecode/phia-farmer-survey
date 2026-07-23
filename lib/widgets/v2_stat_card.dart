import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

/// Large featured statistic card.
///
/// Used for the headline metric (Total Surveys). Animated count, oversized
/// numeral, circular tinted icon, and an optional contextual caption.
class FeaturedStatCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? caption;
  final VoidCallback? onTap;

  const FeaturedStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.caption,
    this.onTap,
  });

  @override
  State<FeaturedStatCard> createState() => _FeaturedStatCardState();
}

class _FeaturedStatCardState extends State<FeaturedStatCard>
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
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void didUpdateWidget(FeaturedStatCard oldWidget) {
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
        borderRadius: V2AppRadius.allXl,
        boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allXl,
        shape: RoundedRectangleBorder(
          borderRadius: V2AppRadius.allXl,
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: V2AppRadius.allXl,
          child: Padding(
            padding: V2AppSpacing.allLg,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              widget.color.withValues(alpha: isDark ? 0.22 : 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(widget.icon, color: widget.color, size: 26),
                      ),
                      const SizedBox(height: 18),
                      AnimatedBuilder(
                        animation: _animation,
                        builder: (context, _) {
                          final intValue = int.tryParse(widget.value) ?? 0;
                          final prev = int.tryParse(_previousValue) ?? 0;
                          final v =
                              (prev + (intValue - prev) * _animation.value)
                                  .round();
                          return Text(
                            '$v',
                            style:
                                theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (widget.caption != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.caption!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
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

/// Compact supporting statistic tile for the secondary metrics row.
class MiniStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const MiniStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: V2AppRadius.allLg,
        boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allLg,
        shape: RoundedRectangleBorder(
          borderRadius: V2AppRadius.allLg,
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: V2AppRadius.allLg,
          child: Padding(
            padding: V2AppSpacing.allMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const Spacer(),
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton for the secondary metrics row.
class MiniStatTileSkeleton extends StatelessWidget {
  const MiniStatTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.12);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allLg,
      ),
      padding: V2AppSpacing.allMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: base, shape: BoxShape.circle),
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 24,
            decoration: BoxDecoration(
              color: base,
              borderRadius: V2AppRadius.allSm,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 56,
            height: 12,
            decoration: BoxDecoration(
              color: base,
              borderRadius: V2AppRadius.allSm,
            ),
          ),
        ],
      ),
    );
  }
}
