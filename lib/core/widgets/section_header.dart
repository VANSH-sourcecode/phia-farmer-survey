import 'package:flutter/material.dart';

/// A reusable section header for dashboards, survey forms, and lists.
///
/// Composes [leading], [title], [subtitle], and [trailing] into a
/// single horizontal row that adapts to available width. All typography
/// comes from [ThemeData.textTheme] — no font sizes or colors hardcoded.
///
/// Usage:
/// ```dart
/// SectionHeader(
///   title: 'Farmer Information',
///   leading: Icon(Icons.person_outline),
/// )
///
/// SectionHeader(
///   title: 'Location Details',
///   subtitle: 'GPS coordinates and village info',
///   trailing: TextButton(label: 'Edit', onPressed: _edit),
/// )
/// ```
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.titleMaxLines = 1,
    this.subtitleMaxLines = 2,
  });

  /// The primary header text.
  ///
  /// Rendered in [TextTheme.titleMedium] with medium weight.
  final String title;

  /// Optional secondary text displayed below the [title].
  ///
  /// Rendered in [TextTheme.bodySmall] with the surface variant colour.
  final String? subtitle;

  /// Optional widget placed before [title], typically an [Icon].
  ///
  /// Spaced 8 dp from the title text.
  final Widget? leading;

  /// Optional widget placed at the end of the header, typically a
  /// [TextButton], [Chip], or counter badge.
  ///
  /// Spaced 8 dp from the title area. Wrapped in a [Row] with its
  /// own [MainAxisSize.min] so it never grows wider than needed.
  final Widget? trailing;

  /// Padding applied around the whole header.
  ///
  /// Defaults to null (no forced padding — lets parent layouts decide).
  /// Typical values: `EdgeInsets.symmetric(vertical: 8)`.
  final EdgeInsetsGeometry? padding;

  /// Vertical alignment of content within the row.
  ///
  /// Defaults to [CrossAxisAlignment.center]. Set to
  /// [CrossAxisAlignment.start] when [subtitle] is long to keep title
  /// and subtitle left-aligned with the leading icon.
  final CrossAxisAlignment crossAxisAlignment;

  /// Maximum visible lines for [title] before ellipsis.
  ///
  /// Defaults to 1. Set to null for unlimited.
  final int? titleMaxLines;

  /// Maximum visible lines for [subtitle] before ellipsis.
  ///
  /// Defaults to 2. Set to null for unlimited.
  final int? subtitleMaxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleText = Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      maxLines: titleMaxLines,
      overflow: TextOverflow.ellipsis,
    );

    final subtitleText = subtitle != null
        ? Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: subtitleMaxLines,
            overflow: TextOverflow.ellipsis,
          )
        : null;

    // Build the leading + title area (and subtitle if present) as a column
    // or a row depending on whether subtitle exists.
    final Widget titleArea;
    if (subtitleText != null) {
      titleArea = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          titleText,
          const SizedBox(height: 2),
          subtitleText,
        ],
      );
    } else {
      titleArea = titleText;
    }

    Widget header = Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 8),
        ],
        Expanded(child: titleArea),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );

    if (padding != null) {
      header = Padding(padding: padding!, child: header);
    }

    return header;
  }
}
