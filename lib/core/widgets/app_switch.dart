import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? subtitle;
  final Color? activeThumbColor;
  final Color? activeTrackColor;
  final Color? inactiveThumbColor;
  final Color? inactiveTrackColor;
  final ImageProvider? activeThumbImage;
  final ImageProvider? inactiveThumbImage;
  final MaterialTapTargetSize? materialTapTargetSize;
  final DragStartBehavior dragStartBehavior;
  final MouseCursor? mouseCursor;
  final Color? focusColor;
  final Color? hoverColor;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final TextStyle? labelStyle;
  final TextStyle? subtitleStyle;

  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.activeThumbColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    this.activeThumbImage,
    this.inactiveThumbImage,
    this.materialTapTargetSize,
    this.dragStartBehavior = DragStartBehavior.start,
    this.mouseCursor,
    this.focusColor,
    this.hoverColor,
    this.focusNode,
    this.autofocus = false,
    this.contentPadding,
    this.enabled = true,
    this.labelStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final switchWidget = Switch(
      value: value,
      onChanged: enabled ? onChanged : null,
      activeThumbColor: activeThumbColor ?? theme.colorScheme.primary,
      activeTrackColor:
          activeTrackColor ?? theme.colorScheme.primary.withValues(alpha: 0.5),
      inactiveThumbColor:
          inactiveThumbColor ??
          theme.colorScheme.onSurface.withValues(alpha: 0.5),
      inactiveTrackColor:
          inactiveTrackColor ?? theme.colorScheme.surfaceContainerHighest,
      activeThumbImage: activeThumbImage,
      inactiveThumbImage: inactiveThumbImage,
      materialTapTargetSize: materialTapTargetSize,
      dragStartBehavior: dragStartBehavior,
      mouseCursor: mouseCursor,
      focusColor: focusColor,
      hoverColor: hoverColor,
      focusNode: focusNode,
      autofocus: autofocus,
    );

    if (label == null && subtitle == null) {
      return switchWidget;
    }

    return InkWell(
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null)
                    Text(
                      label!,
                      style:
                          labelStyle ??
                          theme.textTheme.bodyMedium?.copyWith(
                            color: enabled
                                ? theme.colorScheme.onSurface
                                : theme.disabledColor,
                          ),
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style:
                          subtitleStyle ??
                          theme.textTheme.bodySmall?.copyWith(
                            color: enabled
                                ? theme.colorScheme.onSurface.withValues(
                                    alpha: 0.7,
                                  )
                                : theme.disabledColor,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            switchWidget,
          ],
        ),
      ),
    );
  }
}

class AppSwitchList extends StatelessWidget {
  final List<AppSwitchItem> items;
  final ValueChanged<String>? onChanged;
  final EdgeInsetsGeometry? padding;
  final double spacing;

  const AppSwitchList({
    super.key,
    required this.items,
    this.onChanged,
    this.padding,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: EdgeInsets.only(bottom: spacing),
          child: AppSwitch(
            value: item.value,
            onChanged: item.enabled && onChanged != null
                ? (value) => onChanged!(item.key)
                : null,
            label: item.label,
            subtitle: item.subtitle,
            enabled: item.enabled,
            contentPadding: padding,
          ),
        );
      }).toList(),
    );
  }
}

class AppSwitchItem {
  final String key;
  final bool value;
  final String? label;
  final String? subtitle;
  final bool enabled;

  const AppSwitchItem({
    required this.key,
    required this.value,
    this.label,
    this.subtitle,
    this.enabled = true,
  });
}
