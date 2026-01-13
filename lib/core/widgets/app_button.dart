import 'package:flutter/material.dart';

enum AppButtonVariant { filled, outlined, text, tonal }

enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final IconData? trailingIcon;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.trailingIcon,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = !isDisabled && !isLoading && onPressed != null;

    final buttonStyle = _getButtonStyle(theme, isEnabled);

    final buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: _getIconSize(),
            height: _getIconSize(),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                foregroundColor ?? _getForegroundColor(theme, isEnabled),
              ),
            ),
          ),
        ] else if (icon != null) ...[
          Icon(
            icon,
            size: _getIconSize(),
            color: foregroundColor ?? _getForegroundColor(theme, isEnabled),
          ),
        ],
        if (!isLoading || text.isNotEmpty) ...[
          SizedBox(width: icon != null || isLoading ? 8 : 0),
          Text(text, style: _getTextStyle(theme, isEnabled)),
          SizedBox(width: trailingIcon != null ? 8 : 0),
        ],
        if (trailingIcon != null && !isLoading) ...[
          Icon(
            trailingIcon,
            size: _getIconSize(),
            color: foregroundColor ?? _getForegroundColor(theme, isEnabled),
          ),
        ],
      ],
    );

    final button = SizedBox(
      width: width,
      height: height ?? _getHeight(),
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: buttonStyle,
        child: buttonContent,
      ),
    );

    return button;
  }

  ButtonStyle _getButtonStyle(ThemeData theme, bool isEnabled) {
    final baseStyle = ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? _getBackgroundColor(theme, isEnabled),
      foregroundColor: foregroundColor ?? _getForegroundColor(theme, isEnabled),
      disabledBackgroundColor: theme.disabledColor.withValues(alpha: 0.1),
      disabledForegroundColor: theme.disabledColor,
      elevation: _getElevation(),
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(8),
        side: _getBorderSide(theme, isEnabled),
      ),
    );

    // Apply variant-specific styles
    switch (variant) {
      case AppButtonVariant.filled:
        return baseStyle;

      case AppButtonVariant.outlined:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          elevation: WidgetStateProperty.all(0),
        );

      case AppButtonVariant.text:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          elevation: WidgetStateProperty.all(0),
          padding: WidgetStateProperty.all(_getPadding()),
          side: WidgetStateProperty.all(BorderSide.none),
        );

      case AppButtonVariant.tonal:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return theme.disabledColor.withValues(alpha: 0.1);
            }
            return backgroundColor ?? theme.colorScheme.secondaryContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return theme.disabledColor;
            }
            return foregroundColor ?? theme.colorScheme.onSecondaryContainer;
          }),
        );
    }
  }

  Color _getBackgroundColor(ThemeData theme, bool isEnabled) {
    if (!isEnabled) return theme.disabledColor.withValues(alpha: 0.1);

    switch (variant) {
      case AppButtonVariant.filled:
        return backgroundColor ?? theme.colorScheme.primary;
      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return Colors.transparent;
      case AppButtonVariant.tonal:
        return backgroundColor ?? theme.colorScheme.secondaryContainer;
    }
  }

  Color _getForegroundColor(ThemeData theme, bool isEnabled) {
    if (!isEnabled) return theme.disabledColor;

    switch (variant) {
      case AppButtonVariant.filled:
        return foregroundColor ?? theme.colorScheme.onPrimary;
      case AppButtonVariant.outlined:
        return foregroundColor ?? theme.colorScheme.primary;
      case AppButtonVariant.text:
        return foregroundColor ?? theme.colorScheme.primary;
      case AppButtonVariant.tonal:
        return foregroundColor ?? theme.colorScheme.onSecondaryContainer;
    }
  }

  BorderSide _getBorderSide(ThemeData theme, bool isEnabled) {
    if (variant == AppButtonVariant.outlined && isEnabled) {
      return BorderSide(
        color: borderColor ?? theme.colorScheme.outline,
        width: 1,
      );
    }
    return BorderSide.none;
  }

  double _getElevation() {
    switch (variant) {
      case AppButtonVariant.filled:
      case AppButtonVariant.tonal:
        return 0;
      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return 0;
    }
  }

  double _getHeight() {
    switch (size) {
      case AppButtonSize.small:
        return 36;
      case AppButtonSize.medium:
        return 44;
      case AppButtonSize.large:
        return 52;
    }
  }

  EdgeInsetsGeometry _getPadding() {
    final horizontalPadding = size == AppButtonSize.small ? 12.0 : 16.0;
    return EdgeInsets.symmetric(horizontal: horizontalPadding);
  }

  double _getIconSize() {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 18;
      case AppButtonSize.large:
        return 20;
    }
  }

  TextStyle _getTextStyle(ThemeData theme, bool isEnabled) {
    final baseStyle =
        theme.textTheme.labelLarge?.copyWith(
          color: foregroundColor ?? _getForegroundColor(theme, isEnabled),
        ) ??
        TextStyle(
          color: foregroundColor ?? _getForegroundColor(theme, isEnabled),
        );

    return baseStyle;
  }
}
