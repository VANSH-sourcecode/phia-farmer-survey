import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';
import 'package:phia_farmer_survey/config/theme/app_elevations.dart';
import 'package:phia_farmer_survey/config/theme/app_opacity.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';

/// Visual variant of [AppButton].
enum AppButtonVariant {
  /// Solid brand fill — highest emphasis.
  primary,

  /// Soft tonal fill — medium emphasis.
  secondary,

  /// Border-only — medium emphasis alternative.
  outlined,

  /// Text-only — low emphasis.
  text,

  /// Red-tinted for destructive actions.
  destructive,
}

/// Predefined size for [AppButton].
enum AppButtonSize {
  small,
  medium,
  large;

  double get height => switch (this) {
        AppButtonSize.small => 36,
        AppButtonSize.medium => 44,
        AppButtonSize.large => 52,
      };
}

/// Premium reusable button with Terra design language.
///
/// Supports 5 variants, 3 sizes, loading, disabled, icon, and full-width.
/// Animations: press scale, ripple (via Material theming), elevation shift.
///
/// Usage:
/// ```dart
/// AppButton(
///   label: 'Submit Survey',
///   onPressed: _submit,
///   variant: AppButtonVariant.primary,
///   loading: _saving,
///   expanded: true,
///   leading: Icon(Icons.send),
/// )
/// ```
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool loading;
  final bool expanded;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: AppAnimations.fastest,
      lowerBound: 0.95,
      upperBound: 1.0,
    );
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeOut);
    _scaleCtrl.value = 1.0;
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  VoidCallback? get _effectiveOnPressed =>
      widget.loading ? null : widget.onPressed;

  void _handleTapDown(TapDownDetails _) => _scaleCtrl.reverse();
  void _handleTapUp(TapUpDetails _) => _scaleCtrl.forward();
  void _handleTapCancel() => _scaleCtrl.forward();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disabled = widget.loading || widget.onPressed == null;

    final Widget button = switch (widget.variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: _effectiveOnPressed,
          style: _style(cs, disabled),
          child: _content(cs),
        ),
      AppButtonVariant.secondary => FilledButton.tonal(
          onPressed: _effectiveOnPressed,
          style: _style(cs, disabled),
          child: _content(cs),
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: _effectiveOnPressed,
          style: _style(cs, disabled),
          child: _content(cs),
        ),
      AppButtonVariant.text => TextButton(
          onPressed: _effectiveOnPressed,
          style: _style(cs, disabled),
          child: _content(cs),
        ),
      AppButtonVariant.destructive => FilledButton(
          onPressed: _effectiveOnPressed,
          style: _destructiveStyle(cs, disabled),
          child: _content(cs),
        ),
    };

    final sized = SizedBox(
      width: widget.expanded ? double.infinity : null,
      height: widget.size.height,
      child: button,
    );

    return GestureDetector(
      onTapDown: disabled ? null : _handleTapDown,
      onTapUp: disabled ? null : _handleTapUp,
      onTapCancel: disabled ? null : _handleTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        ),
        child: sized,
      ),
    );
  }

  Widget _content(ColorScheme cs) {
    final color = _textColor(cs);
    final style = AppTypography.textTheme.labelLarge?.copyWith(
      fontWeight: AppTypography.semiBold,
      color: color,
    );

    if (widget.loading) {
      return _Loader(size: widget.size, color: color);
    }

    final hasLeading = widget.leading != null;
    final hasTrailing = widget.trailing != null;

    if (!hasLeading && !hasTrailing) {
      return Text(widget.label, style: style);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasLeading) widget.leading!,
        if (hasLeading) const SizedBox(width: AppSpacing.xs),
        if (widget.label.isNotEmpty)
          Flexible(
            child: Text(widget.label, style: style, overflow: TextOverflow.ellipsis),
          ),
        if (hasTrailing) const SizedBox(width: AppSpacing.xs),
        if (hasTrailing) widget.trailing!,
      ],
    );
  }

  Color _textColor(ColorScheme cs) => switch (widget.variant) {
        AppButtonVariant.primary => cs.onPrimary,
        AppButtonVariant.secondary => cs.onSecondaryContainer,
        AppButtonVariant.outlined => cs.primary,
        AppButtonVariant.text => cs.primary,
        AppButtonVariant.destructive => cs.onError,
      };

  ButtonStyle? _style(ColorScheme cs, bool disabled) {
    final base = switch (widget.variant) {
      AppButtonVariant.primary => FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size == AppButtonSize.small
                ? AppSpacing.md
                : AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          elevation: disabled ? 0 : AppElevations.sm,
        ),
      AppButtonVariant.secondary => FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size == AppButtonSize.small
                ? AppSpacing.md
                : AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          elevation: disabled ? 0 : AppElevations.sm,
        ),
      AppButtonVariant.outlined => OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size == AppButtonSize.small
                ? AppSpacing.md
                : AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: BorderSide(color: cs.outline, width: 1.5),
        ),
      AppButtonVariant.text => TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size == AppButtonSize.small
                ? AppSpacing.sm
                : AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
      AppButtonVariant.destructive => FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size == AppButtonSize.small
                ? AppSpacing.md
                : AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          elevation: disabled ? 0 : AppElevations.sm,
        ),
    };

    return base.copyWith(
      minimumSize: WidgetStatePropertyAll(Size(0, widget.size.height)),
    );
  }

  ButtonStyle? _destructiveStyle(ColorScheme cs, bool disabled) {
    return FilledButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
      padding: EdgeInsets.symmetric(
        horizontal:
            widget.size == AppButtonSize.small ? AppSpacing.md : AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      elevation: disabled ? 0 : AppElevations.sm,
      backgroundColor: cs.error,
      foregroundColor: cs.onError,
      disabledBackgroundColor: cs.error.withValues(alpha: AppOpacity.disabledBackground),
      disabledForegroundColor: cs.onError.withValues(alpha: AppOpacity.disabled),
    ).copyWith(
      minimumSize: WidgetStatePropertyAll(Size(0, widget.size.height)),
    );
  }
}

/// Internal loading spinner sized to button height.
class _Loader extends StatelessWidget {
  const _Loader({required this.size, required this.color});
  final AppButtonSize size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final h = size.height;
    return SizedBox(
      width: h * 0.45,
      height: h * 0.45,
      child: CircularProgressIndicator(
        strokeWidth: h * 0.055,
        color: color,
      ),
    );
  }
}
