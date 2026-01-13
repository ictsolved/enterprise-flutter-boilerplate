import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool? centerTitle;
  final double? toolbarHeight;
  final ShapeBorder? shape;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final TextStyle? titleTextStyle;
  final SystemUiOverlayStyle? systemOverlayStyle;
  final double? scrolledUnderElevation;
  final bool? shadowColor;
  final Color? surfaceTintColor;
  final bool forceMaterialTransparency;

  const AppAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.showBackButton = true,
    this.onBackPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.centerTitle,
    this.toolbarHeight,
    this.shape,
    this.iconTheme,
    this.actionsIconTheme,
    this.titleTextStyle,
    this.systemOverlayStyle,
    this.scrolledUnderElevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.forceMaterialTransparency = false,
  }) : assert(
         title == null || titleWidget == null,
         'Cannot provide both title and titleWidget',
       );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canPop = Navigator.canPop(context);

    return AppBar(
      title: titleWidget ?? (title != null ? Text(title!) : null),
      actions: actions,
      leading:
          leading ??
          (showBackButton && canPop && automaticallyImplyLeading
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBackPressed ?? () => context.pop(),
                )
              : null),
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: backgroundColor ?? colorScheme.surface,
      foregroundColor: foregroundColor ?? colorScheme.onSurface,
      elevation: elevation ?? 0,
      centerTitle: centerTitle ?? true,
      toolbarHeight: toolbarHeight,
      shape: shape,
      iconTheme: iconTheme,
      actionsIconTheme: actionsIconTheme,
      titleTextStyle:
          titleTextStyle ??
          theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
      systemOverlayStyle: systemOverlayStyle,
      scrolledUnderElevation: scrolledUnderElevation,
      shadowColor: shadowColor != null
          ? (shadowColor! ? colorScheme.shadow : Colors.transparent)
          : null,
      surfaceTintColor: surfaceTintColor ?? colorScheme.surfaceTint,
      forceMaterialTransparency: forceMaterialTransparency,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Pre-configured app bar variants
class AppAppBars {
  /// Standard app bar with back button
  static AppAppBar standard({
    required String title,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    Color? backgroundColor,
  }) {
    return AppAppBar(
      title: title,
      actions: actions,
      onBackPressed: onBackPressed,
      backgroundColor: backgroundColor,
      elevation: 0,
    );
  }

  /// App bar without back button (for root screens)
  static AppAppBar root({
    required String title,
    List<Widget>? actions,
    Color? backgroundColor,
  }) {
    return AppAppBar(
      title: title,
      actions: actions,
      showBackButton: false,
      backgroundColor: backgroundColor,
      elevation: 0,
    );
  }

  /// Transparent app bar for hero images or special layouts
  static AppAppBar transparent({
    String? title,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    Color? foregroundColor,
  }) {
    return AppAppBar(
      title: title,
      actions: actions,
      onBackPressed: onBackPressed,
      backgroundColor: Colors.transparent,
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: 0,
      forceMaterialTransparency: true,
    );
  }

  /// App bar with custom title widget
  static AppAppBar custom({
    required Widget titleWidget,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    Color? backgroundColor,
    double? elevation,
  }) {
    return AppAppBar(
      titleWidget: titleWidget,
      actions: actions,
      onBackPressed: onBackPressed,
      backgroundColor: backgroundColor,
      elevation: elevation ?? 0,
    );
  }

  /// Search app bar
  static AppAppBar search({
    required Widget searchField,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    Color? backgroundColor,
  }) {
    return AppAppBar(
      titleWidget: searchField,
      actions: actions,
      onBackPressed: onBackPressed,
      backgroundColor: backgroundColor ?? Colors.grey[50],
      elevation: 1,
    );
  }
}
