import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';
import 'package:phia_farmer_survey/config/theme/app_elevations.dart';

/// Card elevation variant for the Terra design language.
enum AppCardVariant {
  /// Flat card with subtle border — default. Suitable for forms, settings.
  outlined,

  /// No border, no shadow — blends into the background. For dense layouts.
  filled,

  /// Lifted with shadow — for content that needs separation.
  elevated,
}

/// Premium reusable card with press animation.
///
/// Delegates base styling to [CardTheme] and adds interactive animation
/// when [onTap] is provided. Supports 3 elevation variants.
///
/// Usage:
/// ```dart
/// AppCard(
///   onTap: _handleTap,
///   child: Text('Farmer details'),
/// )
///
/// AppCard(
///   variant: AppCardVariant.elevated,
///   padding: const EdgeInsets.all(16),
///   child: Column(...),
/// )
/// ```
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.variant = AppCardVariant.outlined,
    this.padding,
    this.margin,
    this.clipBehavior,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final AppCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Clip? clipBehavior;
  final String? semanticLabel;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _elevCtrl;
  late Animation<double> _elevAnim;

  @override
  void initState() {
    super.initState();
    _elevCtrl = AnimationController(
      vsync: this,
      duration: AppAnimations.fastest,
    );
    _elevAnim = CurvedAnimation(parent: _elevCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _elevCtrl.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap != null) _elevCtrl.forward();
  }

  void _handleTapUp(TapUpDetails _) => _elevCtrl.reverse();
  void _handleTapCancel() => _elevCtrl.reverse();

  double get _baseElevation => switch (widget.variant) {
        AppCardVariant.outlined => 0,
        AppCardVariant.filled => 0,
        AppCardVariant.elevated => AppElevations.sm,
      };

  @override
  Widget build(BuildContext context) {
    final cardShape = CardTheme.of(context).shape;

    Widget cardChild = _buildChild(cardShape);

    if (widget.semanticLabel != null) {
      cardChild = Semantics(label: widget.semanticLabel, child: cardChild);
    }

    // Determine the effective card shape based on variant
    final effectiveShape = switch (widget.variant) {
      AppCardVariant.outlined => cardShape,
      AppCardVariant.filled => cardShape,
      AppCardVariant.elevated => cardShape,
    };

    final double currentElev =
        _baseElevation + (_elevAnim.value * AppElevations.sm);

    Widget card = Card(
      clipBehavior: widget.clipBehavior,
      elevation: currentElev,
      shape: effectiveShape,
      color: switch (widget.variant) {
        AppCardVariant.outlined => null,
        AppCardVariant.filled => Theme.of(context).colorScheme.surfaceContainerHighest,
        AppCardVariant.elevated => null,
      },
      surfaceTintColor: Colors.transparent,
      child: cardChild,
    );

    if (widget.margin != null) {
      card = Padding(padding: widget.margin!, child: card);
    }

    if (widget.onTap != null) {
      card = GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: card,
      );
    }

    return card;
  }

  Widget _buildChild(ShapeBorder? cardShape) {
    Widget inner = widget.child;

    if (widget.padding != null) {
      inner = Padding(padding: widget.padding!, child: inner);
    }

    if (widget.onTap != null) {
      inner = InkWell(
        customBorder: cardShape,
        onTap: widget.onTap,
        child: inner,
      );
    }

    return inner;
  }
}
