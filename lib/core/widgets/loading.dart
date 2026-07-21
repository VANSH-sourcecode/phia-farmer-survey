import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';
import 'package:phia_farmer_survey/config/theme/app_opacity.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';

/// Loading skeleton / shimmer components for the Terra design language.
///
/// Usage:
/// ```dart
/// LoadingSkeleton.card()
/// LoadingSkeleton.list(itemCount: 5)
/// ```
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.color,
  });

  /// A skeleton box mimicking a card.
  factory LoadingSkeleton.card({Key? key}) => LoadingSkeleton(
        key: key,
        width: double.infinity,
        height: 120,
        borderRadius: AppRadius.lgRadius,
      );

  /// A skeleton circle for avatars.
  factory LoadingSkeleton.avatar({Key? key, double size = 48}) =>
      LoadingSkeleton(
        key: key,
        width: size,
        height: size,
        borderRadius: BorderRadius.circular(size / 2),
      );

  /// A skeleton text line.
  factory LoadingSkeleton.text({Key? key, double? width}) => LoadingSkeleton(
        key: key,
        width: width,
        height: 14,
        borderRadius: AppRadius.smRadius,
      );

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final effectiveRadius = borderRadius ?? AppRadius.smRadius;

    return _Shimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ??
              cs.surfaceContainerHighest.withValues(
                  alpha: AppOpacity.surfaceHighlight),
          borderRadius: effectiveRadius,
        ),
      ),
    );
  }
}

/// A shimmer animation wrapper.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});
  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
    )..repeat();
    _anim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.fastOutSlowIn),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            cs.surfaceContainerHighest.withValues(alpha: 0.4),
            Colors.transparent,
          ],
          stops: [_anim.value - 0.3, _anim.value, _anim.value + 0.3],
        ).createShader(bounds),
        blendMode: BlendMode.lighten,
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Scaffold-like loading placeholder for lists.
class LoadingList extends StatelessWidget {
  const LoadingList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 80,
  });

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: itemCount,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: SizedBox(
          height: itemHeight,
          child: LoadingSkeleton.card(),
        ),
      ),
    );
  }
}
