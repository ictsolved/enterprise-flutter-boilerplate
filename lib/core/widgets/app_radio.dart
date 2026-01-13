import 'package:flutter/material.dart';

class AppRadio<T> extends StatelessWidget {
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? subtitle;
  final Color? activeColor;
  final MaterialTapTargetSize? materialTapTargetSize;
  final VisualDensity? visualDensity;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final TextStyle? labelStyle;
  final TextStyle? subtitleStyle;

  const AppRadio({
    super.key,
    required this.value,
    this.groupValue, // Deprecated: Use AppRadioGroup instead
    this.onChanged, // Deprecated: Use AppRadioGroup instead
    this.label,
    this.subtitle,
    this.activeColor,
    this.materialTapTargetSize,
    this.visualDensity,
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

    final radio = Radio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: enabled ? onChanged : null,
      activeColor: activeColor ?? theme.colorScheme.primary,
      materialTapTargetSize: materialTapTargetSize,
      visualDensity: visualDensity,
      focusNode: focusNode,
      autofocus: autofocus,
    );

    if (label == null && subtitle == null) {
      return radio;
    }

    return InkWell(
      onTap: enabled && onChanged != null ? () => onChanged!(value) : null,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            radio,
            const SizedBox(width: 8),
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
          ],
        ),
      ),
    );
  }
}

class AppRadioGroup<T> extends StatefulWidget {
  final List<AppRadioItem<T>> items;
  final T? selectedValue;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final Axis direction;
  final double spacing;
  final EdgeInsetsGeometry? padding;

  const AppRadioGroup({
    super.key,
    required this.items,
    this.selectedValue,
    this.onChanged,
    this.enabled = true,
    this.direction = Axis.vertical,
    this.spacing = 8,
    this.padding,
  });

  @override
  State<AppRadioGroup<T>> createState() => _AppRadioGroupState<T>();
}

class _AppRadioGroupState<T> extends State<AppRadioGroup<T>> {
  late T? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.selectedValue;
  }

  @override
  void didUpdateWidget(AppRadioGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue) {
      _selectedValue = widget.selectedValue;
    }
  }

  void _onSelectionChanged(T? value) {
    if (value != null) {
      setState(() => _selectedValue = value);
      widget.onChanged?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radioWidgets = widget.items.map((item) {
      return AppRadio<T>(
        value: item.value,
        groupValue: _selectedValue,
        onChanged: widget.enabled && widget.onChanged != null
            ? _onSelectionChanged
            : null,
        label: item.label,
        subtitle: item.subtitle,
        enabled: widget.enabled,
        contentPadding: widget.padding,
      );
    }).toList();

    return widget.direction == Axis.vertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _addSpacing(radioWidgets, widget.spacing),
          )
        : Row(children: _addSpacing(radioWidgets, widget.spacing));
  }

  List<Widget> _addSpacing(List<Widget> children, double spacing) {
    if (children.isEmpty) return children;

    final result = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(
          SizedBox(
            width: widget.direction == Axis.horizontal ? spacing : 0,
            height: widget.direction == Axis.vertical ? spacing : 0,
          ),
        );
      }
    }
    return result;
  }
}

class AppRadioItem<T> {
  final T value;
  final String? label;
  final String? subtitle;

  const AppRadioItem({required this.value, this.label, this.subtitle});
}
