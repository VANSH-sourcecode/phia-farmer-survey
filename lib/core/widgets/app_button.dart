import 'package:flutter/material.dart';

/// Visual variant of [AppButton].
///
/// Extend with `destructive`, `success`, etc. by adding entries here and
/// mapping their loader colours inside [_Loader].
/// ponytail: loading-state spinner colour is a derived feel — move to a
/// ThemeData extension when Flutter supports spinner theming natively.
enum AppButtonVariant { filled, outlined, text }

/// Predefined size for [AppButton].
enum AppButtonSize {
  small,
  medium,
  large;

  double get height {
    return switch (this) {
      AppButtonSize.small => 36,
      AppButtonSize.medium => 44,
      AppButtonSize.large => 52,
    };
  }
}

/// Single reusable button widget.
///
/// Delegates visual styling (colors, shape, text style) to
/// [ThemeData]'s `FilledButtonTheme`, `OutlinedButtonTheme`,
/// and `TextButtonTheme`. Controls only layout (size, expanded width)
/// and behaviour (loading disables the button).
///
/// Usage:
/// ```dart
/// AppButton(
///   label: 'Save',
///   onPressed: _save,
///   variant: AppButtonVariant.filled,
///   loading: _saving,
///   leading: Icon(Icons.save),
///   expanded: true,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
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

  VoidCallback? get _effectiveOnPressed => loading ? null : onPressed;

  @override
  Widget build(BuildContext context) {
    final Widget button = switch (variant) {
      AppButtonVariant.filled => FilledButton(
          onPressed: _effectiveOnPressed,
          style: _sizeStyle,
          child: _buildContent(context),
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: _effectiveOnPressed,
          style: _sizeStyle,
          child: _buildContent(context),
        ),
      AppButtonVariant.text => TextButton(
          onPressed: _effectiveOnPressed,
          style: _sizeStyle,
          child: _buildContent(context),
        ),
    };

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }

  Widget _buildContent(BuildContext context) {
    if (loading) {
      return _Loader(size: size, variant: variant);
    }

    final hasLeading = leading != null;
    final hasTrailing = trailing != null;

    // Plain text — no row wrapper needed.
    if (!hasLeading && !hasTrailing) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasLeading) leading!,
        if (hasLeading && label.isNotEmpty) const SizedBox(width: 8),
        if (label.isNotEmpty)
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
        if (hasTrailing && label.isNotEmpty) const SizedBox(width: 8),
        if (hasTrailing) trailing!,
      ],
    );
  }

  ButtonStyle? get _sizeStyle {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, size.height)),
    );
  }
}

/// Internal loading spinner.
///
/// Sized to the button's height and coloured to match the variant's
/// foreground text colour from the ambient colour scheme.
class _Loader extends StatelessWidget {
  const _Loader({required this.size, required this.variant});

  final AppButtonSize size;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final color = switch (variant) {
      AppButtonVariant.filled => Theme.of(context).colorScheme.onPrimary,
      AppButtonVariant.outlined => Theme.of(context).colorScheme.primary,
      AppButtonVariant.text => Theme.of(context).colorScheme.primary,
    };

    final h = size.height;
    return SizedBox(
      width: h * 0.5,
      height: h * 0.5,
      child: CircularProgressIndicator(
        strokeWidth: h * 0.055,
        color: color,
      ),
    );
  }
}
