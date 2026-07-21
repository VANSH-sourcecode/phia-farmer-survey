import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';

/// A reusable section header for dashboards, survey forms, and lists.
///
/// Composes [leading], [title], [subtitle], and [trailing] into a
/// single horizontal row.  Optionally shows a [divider] below.
///
/// Usage:
/// ```dart
/// SectionHeader(
///   title: 'Farmer Information',
///   leading: Icon(Icons.person_outline),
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
    this.divider = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final CrossAxisAlignment crossAxisAlignment;
  final int? titleMaxLines;
  final int? subtitleMaxLines;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final titleText = Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: AppTypography.semiBold,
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

    Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.xs),
            ],
            Expanded(child: titleArea),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.xs),
              trailing!,
            ],
          ],
        ),
        if (divider) ...[
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, thickness: 1),
        ],
      ],
    );

    if (padding != null) {
      header = Padding(padding: padding!, child: header);
    }

    return header;
  }
}
