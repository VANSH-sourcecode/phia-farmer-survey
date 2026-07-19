import 'package:flutter/material.dart';

/// Single reusable card widget.
///
/// Delegates visual styling (colors, elevation, shape) entirely to
/// [ThemeData]'s [CardThemeData]. Controls only layout (padding, margin)
/// and behaviour (tappable when [onTap] is provided).
///
/// Usage:
/// ```dart
/// AppCard(
///   onTap: _handleTap,
///   child: Text('Farmer details'),
/// )
///
/// AppCard(
///   padding: const EdgeInsets.all(16),
///   margin: const EdgeInsets.symmetric(vertical: 8),
///   child: Column(children: [...]),
/// )
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.clipBehavior,
    this.semanticLabel,
  });

  /// The primary content of the card.
  final Widget child;

  /// Called when the card is tapped.
  ///
  /// When provided, the card becomes tappable with an ink splash effect.
  /// When null, the card behaves as a static container.
  final VoidCallback? onTap;

  /// Inner padding applied around [child] inside the card.
  ///
  /// Defaults to null (no added padding — content fills to the card's
  /// own [CardThemeData] insets, if any).
  final EdgeInsetsGeometry? padding;

  /// Outer margin applied around the card.
  ///
  /// Defaults to null (no margin).
  final EdgeInsetsGeometry? margin;

  /// Clipping behaviour applied to the card.
  ///
  /// Defaults to [Clip.antiAlias] from the [CardThemeData], which clips
  /// ink splashes and content to the card's rounded shape.
  final Clip? clipBehavior;

  /// Semantic label for accessibility.
  ///
  /// Applied to a [Semantics] wrapper around the card.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // Read the card's shape from the theme so InkWell.customBorder
    // matches the rounded corners exactly. Without this the highlight
    // overlay stays rectangular — clipping hides it visually, but the
    // splash boundary is wrong when clipBehavior is overridden to none.
    final cardShape = CardTheme.of(context).shape;

    Widget cardChild = _buildChild(cardShape);

    // No container:true — let the label merge onto the InkWell's own
    // tap semantics node so screen readers associate them as one unit.
    if (semanticLabel != null) {
      cardChild = Semantics(
        label: semanticLabel,
        child: cardChild,
      );
    }

    Widget card = Card(
      clipBehavior: clipBehavior,
      child: cardChild,
    );

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }

  /// Builds the inner content, optionally wrapping in [InkWell]
  /// when [onTap] is provided.
  Widget _buildChild(ShapeBorder? cardShape) {
    if (onTap != null) {
      return InkWell(
        customBorder: cardShape,
        onTap: onTap,
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      );
    }

    return padding != null
        ? Padding(padding: padding!, child: child)
        : child;
  }
}
