import 'package:flutter/material.dart';

class AppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final String? subtitle;
  final bool tristate;
  final Color? activeColor;
  final Color? checkColor;
  final Color? fillColor;
  final MaterialTapTargetSize? materialTapTargetSize;
  final VisualDensity? visualDensity;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final TextStyle? labelStyle;
  final TextStyle? subtitleStyle;

  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.tristate = false,
    this.activeColor,
    this.checkColor,
    this.fillColor,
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

    final checkbox = Checkbox(
      value: value,
      onChanged: enabled ? onChanged : null,
      tristate: tristate,
      activeColor: activeColor ?? theme.colorScheme.primary,
      checkColor: checkColor ?? theme.colorScheme.onPrimary,
      fillColor: fillColor != null
          ? WidgetStateProperty.all(fillColor)
          : WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return theme.disabledColor;
              }
              if (states.contains(WidgetState.selected)) {
                return activeColor ?? theme.colorScheme.primary;
              }
              return theme.colorScheme.surface;
            }),
      materialTapTargetSize: materialTapTargetSize,
      visualDensity: visualDensity,
      focusNode: focusNode,
      autofocus: autofocus,
    );

    if (label == null && subtitle == null) {
      return checkbox;
    }

    return InkWell(
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            checkbox,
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

class AppCheckboxGroup<T> extends StatefulWidget {
  final List<AppCheckboxItem<T>> items;
  final List<T> selectedValues;
  final ValueChanged<List<T>>? onChanged;
  final bool enabled;
  final Axis direction;
  final double spacing;
  final EdgeInsetsGeometry? padding;

  const AppCheckboxGroup({
    super.key,
    required this.items,
    required this.selectedValues,
    this.onChanged,
    this.enabled = true,
    this.direction = Axis.vertical,
    this.spacing = 8,
    this.padding,
  });

  @override
  State<AppCheckboxGroup<T>> createState() => _AppCheckboxGroupState<T>();
}

class _AppCheckboxGroupState<T> extends State<AppCheckboxGroup<T>> {
  late List<T> _selectedValues;

  @override
  void initState() {
    super.initState();
    _selectedValues = List.from(widget.selectedValues);
  }

  @override
  void didUpdateWidget(AppCheckboxGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValues != widget.selectedValues) {
      _selectedValues = List.from(widget.selectedValues);
    }
  }

  void _onItemChanged(T value, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedValues.add(value);
      } else {
        _selectedValues.remove(value);
      }
    });
    widget.onChanged?.call(_selectedValues);
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.items.map((item) {
      return AppCheckbox(
        value: _selectedValues.contains(item.value),
        onChanged: widget.enabled && widget.onChanged != null
            ? (value) => _onItemChanged(item.value, value ?? false)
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
            children: _addSpacing(children, widget.spacing),
          )
        : Row(children: _addSpacing(children, widget.spacing));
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

class AppCheckboxItem<T> {
  final T value;
  final String? label;
  final String? subtitle;

  const AppCheckboxItem({required this.value, this.label, this.subtitle});
}
