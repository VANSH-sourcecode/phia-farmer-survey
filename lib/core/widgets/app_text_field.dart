import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Visual variant for [AppTextField].
enum AppTextFieldVariant { outlined, filled }

/// Single reusable text field widget.
///
/// Wraps [TextFormField] and inherits all visual styling from
/// [ThemeData]'s [InputDecorationTheme]. Does not hardcode colors,
/// typography, spacing, or border radius that the theme already provides.
///
/// Adds built-in features:
/// - Password visibility toggle when [obscureText] is true.
/// - Loading state that disables editing while keeping the field visible.
/// - Clean composition with [prefix]/[suffix] widgets alongside icons.
///
/// Usage:
/// ```dart
/// AppTextField(
///   label: 'Farmer Name',
///   controller: _nameCtrl,
///   validator: Validators.validateRequired,
///   prefixIcon: Icon(Icons.person_outline),
///   textCapitalization: TextCapitalization.words,
/// )
///
/// AppTextField(
///   label: 'Password',
///   obscureText: true,
///   controller: _passwordCtrl,
/// )
///
/// AppTextField(
///   label: 'Loading…',
///   loading: true,
///   controller: _ctrl,
/// )
/// ```
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.loading = false,
    this.variant = AppTextFieldVariant.outlined,
  });

  /// Label displayed above or inside the field.
  final String? label;

  /// Placeholder hint text.
  final String? hint;

  /// Descriptive helper text below the field.
  final String? helperText;

  /// Error text displayed below the field.
  final String? errorText;

  /// Text editing controller.
  final TextEditingController? controller;

  /// Focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Validation callback.
  final FormFieldValidator<String>? validator;

  /// When to validate automatically.
  final AutovalidateMode? autovalidateMode;

  /// Keyboard type for text input.
  final TextInputType? keyboardType;

  /// Action button on the keyboard.
  final TextInputAction? textInputAction;

  /// Capitalization behaviour.
  final TextCapitalization textCapitalization;

  /// Input formatters for restricting input.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether to obscure text (e.g. for passwords).
  final bool obscureText;

  /// Whether the field is enabled for user interaction.
  final bool enabled;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether to autofocus on mount.
  final bool autofocus;

  /// Leading widget inside the decoration (before the text).
  /// Rendered before [prefixIcon] if both provided.
  final Widget? prefix;

  /// Trailing widget inside the decoration (after the text).
  /// Rendered after [suffixIcon] if both provided.
  final Widget? suffix;

  /// Leading icon inside the decoration.
  final Widget? prefixIcon;

  /// Trailing icon inside the decoration.
  final Widget? suffixIcon;

  /// Maximum number of visible text lines.
  final int maxLines;

  /// Minimum number of visible text lines.
  final int? minLines;

  /// Maximum character length.
  final int? maxLength;

  /// Called when the value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// When true, disables editing (useful during async loading).
  /// The field remains visible but cannot be interacted with.
  final bool loading;

  /// Visual variant of the text field.
  ///
  /// Controls whether the field has a filled background or a transparent
  /// background with an outline border.
  final AppTextFieldVariant variant;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = false;

  bool get _isEnabled => widget.enabled && !widget.loading;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync internal obscuring state when the widget is toggled externally.
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  void _toggleObscured() {
    setState(() => _obscured = !_obscured);
  }

  /// Builds the suffixIcon slot, composing a user-provided [suffixIcon]
  /// with the password visibility toggle when applicable.
  ///
  /// Does not touch [suffix] — that goes directly into the decoration.
  Widget? _buildSuffixIcon() {
    final hasIcon = widget.suffixIcon != null;
    final showToggle = widget.obscureText;

    if (!showToggle && !hasIcon) return null;

    final children = <Widget>[];
    if (hasIcon) children.add(widget.suffixIcon!);
    if (showToggle) {
      children.add(
        IconButton(
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: _toggleObscured,
          tooltip: _obscured ? 'Show password' : 'Hide password',
        ),
      );
    }

    if (children.length == 1) return children.first;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  InputDecoration _buildDecoration() {
    return InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      prefix: widget.prefix,
      suffix: widget.suffix,
      prefixIcon: widget.prefixIcon,
      suffixIcon: _buildSuffixIcon(),
      // ponytail: variant-specific fill/border overrides assume the
      // InputDecorationTheme is the primary source. Drop these overrides
      // when InputDecorationTheme natively supports a variant distinction.
      filled: widget.variant == AppTextFieldVariant.filled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      obscureText: _obscured,
      enabled: _isEnabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      decoration: _buildDecoration(),
    );
  }
}
