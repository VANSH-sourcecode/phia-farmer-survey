import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Visual variant for [AppTextField].
enum AppTextFieldVariant { outlined, filled }

/// Semantic variant for [AppTextField].
enum AppTextFieldType { normal, search }

/// Premium text field with Terra design language.
///
/// Builds on [TextFormField] and theme's [InputDecorationTheme].
/// Adds: password toggle, search mode, consistent labelling.
///
/// Usage:
/// ```dart
/// AppTextField(
///   label: 'Farmer Name',
///   controller: _nameCtrl,
///   prefixIcon: Icon(Icons.person_outline),
///   validator: Validators.validateRequired,
/// )
///
/// AppTextField(
///   type: AppTextFieldType.search,
///   hint: 'Search surveys...',
///   onChanged: _onSearch,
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
    this.type = AppTextFieldType.normal,
    this.onClear,
  });

  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool loading;
  final AppTextFieldVariant variant;
  final AppTextFieldType type;
  final VoidCallback? onClear;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = false;
  late TextEditingController _effectiveCtrl;
  bool _hasText = false;

  bool get _isEnabled => widget.enabled && !widget.loading;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _effectiveCtrl = widget.controller ?? TextEditingController();
    _effectiveCtrl.addListener(_onCtrlChanged);
    _hasText = _effectiveCtrl.text.isNotEmpty;
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
    // Track controller replacement
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onCtrlChanged);
      _effectiveCtrl = widget.controller ?? TextEditingController();
      _effectiveCtrl.addListener(_onCtrlChanged);
      _hasText = _effectiveCtrl.text.isNotEmpty;
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _effectiveCtrl.dispose();
    if (widget.controller != null) widget.controller?.removeListener(_onCtrlChanged);
    super.dispose();
  }

  void _onCtrlChanged() {
    final has = _effectiveCtrl.text.isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  void _toggleObscured() => setState(() => _obscured = !_obscured);

  Widget? _buildSuffixIcon() {
    final hasIcon = widget.suffixIcon != null;
    final showToggle = widget.obscureText;
    final isSearch = widget.type == AppTextFieldType.search;

    // Search: show clear button when text is present
    if (isSearch && _hasText) {
      return IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: () {
          _effectiveCtrl.clear();
          widget.onChanged?.call('');
          widget.onClear?.call();
        },
        tooltip: 'Clear',
      );
    }

    // Search: show search icon when no text
    if (isSearch && !_hasText) {
      return const Icon(Icons.search_rounded);
    }

    if (!showToggle && !hasIcon) return null;

    final children = <Widget>[];
    if (hasIcon) children.add(widget.suffixIcon!);
    if (showToggle) {
      children.add(
        IconButton(
          icon: Icon(
            _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: _toggleObscured,
          tooltip: _obscured ? 'Show password' : 'Hide password',
        ),
      );
    }

    if (children.length == 1) return children.first;
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  InputDecoration _buildDecoration() {
    final isSearch = widget.type == AppTextFieldType.search;

    return InputDecoration(
      labelText: isSearch ? null : widget.label,
      hintText: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      prefix: widget.prefix,
      suffix: widget.suffix,
      prefixIcon: isSearch ? const Icon(Icons.search_rounded) : widget.prefixIcon,
      suffixIcon: _buildSuffixIcon(),
      filled: widget.variant == AppTextFieldVariant.filled || isSearch,
      // ponytail: variant fill override — drop when theme supports variant toggle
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
