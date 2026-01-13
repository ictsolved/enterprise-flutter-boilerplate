import 'package:flutter/material.dart';
import 'widgets.dart';

enum AppDialogType { info, success, warning, error, confirmation }

class AppDialog extends StatelessWidget {
  final String title;
  final String message;
  final AppDialogType type;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final Widget? customContent;
  final bool showCancelButton;
  final bool barrierDismissible;

  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    this.type = AppDialogType.info,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.customContent,
    this.showCancelButton = true,
    this.barrierDismissible = true,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required String message,
    AppDialogType type = AppDialogType.info,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    Widget? customContent,
    bool showCancelButton = true,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AppDialog(
        title: title,
        message: message,
        type: type,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        customContent: customContent,
        showCancelButton: showCancelButton,
        barrierDismissible: barrierDismissible,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          _buildIcon(),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          if (customContent != null) ...[
            const SizedBox(height: 16),
            customContent!,
          ],
        ],
      ),
      actions: [
        if (showCancelButton)
          TextButton(
            onPressed: onCancel ?? () => Navigator.of(context).pop(),
            child: Text(
              cancelText ?? 'Cancel',
              style: TextStyle(color: theme.colorScheme.primary),
            ),
          ),
        AppButton(
          text: confirmText ?? _getDefaultConfirmText(),
          onPressed: onConfirm ?? () => Navigator.of(context).pop(),
          variant: _getButtonVariant(),
        ),
      ],
      actionsPadding: const EdgeInsets.all(16),
    );
  }

  Widget _buildIcon() {
    final iconData = _getIconData();
    final color = _getIconColor();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color, size: 24),
    );
  }

  IconData _getIconData() {
    switch (type) {
      case AppDialogType.info:
        return Icons.info_outline;
      case AppDialogType.success:
        return Icons.check_circle_outline;
      case AppDialogType.warning:
        return Icons.warning_amber_outlined;
      case AppDialogType.error:
        return Icons.error_outline;
      case AppDialogType.confirmation:
        return Icons.help_outline;
    }
  }

  Color _getIconColor() {
    switch (type) {
      case AppDialogType.info:
        return Colors.blue;
      case AppDialogType.success:
        return Colors.green;
      case AppDialogType.warning:
        return Colors.orange;
      case AppDialogType.error:
        return Colors.red;
      case AppDialogType.confirmation:
        return Colors.blue;
    }
  }

  String _getDefaultConfirmText() {
    switch (type) {
      case AppDialogType.confirmation:
        return 'Confirm';
      case AppDialogType.error:
        return 'OK';
      default:
        return 'OK';
    }
  }

  AppButtonVariant _getButtonVariant() {
    switch (type) {
      case AppDialogType.error:
        return AppButtonVariant.filled;
      case AppDialogType.confirmation:
        return AppButtonVariant.filled;
      default:
        return AppButtonVariant.filled;
    }
  }
}
