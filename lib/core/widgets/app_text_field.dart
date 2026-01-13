import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppTextFieldVariant { outlined, filled, underlined }

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final AutovalidateMode? autovalidateMode;
  final AppTextFieldVariant variant;
  final double? borderRadius;
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? style;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final TextStyle? helperStyle;

  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onTap,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.focusNode,
    this.autovalidateMode,
    this.variant = AppTextFieldVariant.outlined,
    this.borderRadius,
    this.fillColor,
    this.contentPadding,
    this.style,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.helperStyle,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
    _focusNode = widget.focusNode ?? FocusNode();
    _obscureText = widget.obscureText;

    if (widget.initialValue != null && widget.controller == null) {
      _controller.text = widget.initialValue!;
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    InputDecoration decoration = _buildInputDecoration(theme);

    Widget textField = TextFormField(
      controller: _controller,
      focusNode: _focusNode,
      decoration: decoration,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: _obscureText,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onEditingComplete: widget.onEditingComplete,
      onFieldSubmitted: widget.onFieldSubmitted,
      autovalidateMode: widget.autovalidateMode,
      style: widget.style ?? theme.textTheme.bodyLarge,
    );

    return textField;
  }

  InputDecoration _buildInputDecoration(ThemeData theme) {
    final borderRadius = BorderRadius.circular(widget.borderRadius ?? 8);

    OutlineInputBorder getOutlineBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    UnderlineInputBorder getUnderlineBorder(Color color, {double width = 1}) {
      return UnderlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final baseDecoration = InputDecoration(
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      prefixIcon: widget.prefixIcon,
      suffixIcon: _buildSuffixIcon(),
      filled: widget.variant == AppTextFieldVariant.filled,
      fillColor:
          widget.fillColor ??
          (widget.variant == AppTextFieldVariant.filled
              ? theme.inputDecorationTheme.fillColor
              : null),
      contentPadding:
          widget.contentPadding ?? theme.inputDecorationTheme.contentPadding,
      labelStyle: widget.labelStyle,
      hintStyle: widget.hintStyle,
      errorStyle: widget.errorStyle,
      helperStyle: widget.helperStyle,
    );

    switch (widget.variant) {
      case AppTextFieldVariant.outlined:
        return baseDecoration.copyWith(
          border: getOutlineBorder(
            theme.inputDecorationTheme.border?.borderSide.color ??
                theme.colorScheme.outline,
          ),
          enabledBorder: getOutlineBorder(
            theme.inputDecorationTheme.enabledBorder?.borderSide.color ??
                theme.colorScheme.outline,
          ),
          focusedBorder: getOutlineBorder(theme.colorScheme.primary, width: 2),
          errorBorder: getOutlineBorder(theme.colorScheme.error),
          focusedErrorBorder: getOutlineBorder(
            theme.colorScheme.error,
            width: 2,
          ),
        );

      case AppTextFieldVariant.filled:
        return baseDecoration.copyWith(
          border: getOutlineBorder(Colors.transparent),
          enabledBorder: getOutlineBorder(Colors.transparent),
          focusedBorder: getOutlineBorder(theme.colorScheme.primary, width: 2),
          errorBorder: getOutlineBorder(theme.colorScheme.error),
          focusedErrorBorder: getOutlineBorder(
            theme.colorScheme.error,
            width: 2,
          ),
        );

      case AppTextFieldVariant.underlined:
        return baseDecoration.copyWith(
          border: getUnderlineBorder(
            theme.inputDecorationTheme.border?.borderSide.color ??
                theme.colorScheme.outline,
          ),
          enabledBorder: getUnderlineBorder(
            theme.inputDecorationTheme.enabledBorder?.borderSide.color ??
                theme.colorScheme.outline,
          ),
          focusedBorder: getUnderlineBorder(
            theme.colorScheme.primary,
            width: 2,
          ),
          errorBorder: getUnderlineBorder(theme.colorScheme.error),
          focusedErrorBorder: getUnderlineBorder(
            theme.colorScheme.error,
            width: 2,
          ),
        );
    }
  }

  Widget? _buildSuffixIcon() {
    if (widget.obscureText && widget.suffixIcon == null) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }
    return widget.suffixIcon;
  }
}
