import 'package:flutter/material.dart';

/// A flexible wrapper that adds pull-to-refresh functionality to any scrollable content
/// Works with ListView, GridView, SingleChildScrollView, or any scrollable widget
class RefreshableContent extends StatelessWidget {
  /// The scrollable content to wrap with refresh functionality
  final Widget child;

  /// Callback when user pulls to refresh
  /// Return a Future to show loading indicator until refresh completes
  final Future<void> Function()? onRefresh;

  /// Custom refresh indicator color
  final Color? refreshIndicatorColor;

  /// Custom refresh indicator background color
  final Color? refreshIndicatorBackgroundColor;

  /// Displacement for the refresh indicator
  final double displacement;

  /// Edge offset for the refresh indicator
  final double edgeOffset;

  /// Custom refresh indicator stroke width
  final double strokeWidth;

  /// Custom refresh trigger pull distance
  final double triggerModeOffset;

  /// Notification predicate to filter notifications
  final bool Function(ScrollNotification)? notificationPredicate;

  /// Semantics label for the refresh indicator
  final String? semanticsLabel;

  /// Semantics value for the refresh indicator
  final String? semanticsValue;

  const RefreshableContent({
    super.key,
    required this.child,
    this.onRefresh,
    this.refreshIndicatorColor,
    this.refreshIndicatorBackgroundColor,
    this.displacement = 40.0,
    this.edgeOffset = 0.0,
    this.strokeWidth = 2.0,
    this.triggerModeOffset = 100.0,
    this.notificationPredicate,
    this.semanticsLabel,
    this.semanticsValue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // If no refresh callback provided, just return the child
    if (onRefresh == null) {
      return child;
    }

    return RefreshIndicator(
      onRefresh: onRefresh!,
      color: refreshIndicatorColor ?? theme.colorScheme.primary,
      backgroundColor:
          refreshIndicatorBackgroundColor ?? theme.colorScheme.surface,
      displacement: displacement,
      edgeOffset: edgeOffset,
      strokeWidth: strokeWidth,
      triggerMode: RefreshIndicatorTriggerMode.onEdge,
      notificationPredicate:
          notificationPredicate ?? defaultScrollNotificationPredicate,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
      child: child,
    );
  }
}

/// Pre-configured refreshable variants for common use cases
class RefreshableContents {
  /// Refreshable ListView
  static RefreshableContent list({
    required Future<void> Function() onRefresh,
    required List<Widget> children,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    bool shrinkWrap = false,
    Key? key,
    Color? refreshIndicatorColor,
  }) {
    return RefreshableContent(
      key: key,
      onRefresh: onRefresh,
      refreshIndicatorColor: refreshIndicatorColor,
      child: ListView(
        padding: padding ?? const EdgeInsets.all(16),
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        shrinkWrap: shrinkWrap,
        children: children,
      ),
    );
  }

  /// Refreshable ListView.builder
  static RefreshableContent listBuilder({
    required Future<void> Function() onRefresh,
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    bool shrinkWrap = false,
    Key? key,
    Color? refreshIndicatorColor,
  }) {
    return RefreshableContent(
      key: key,
      onRefresh: onRefresh,
      refreshIndicatorColor: refreshIndicatorColor,
      child: ListView.builder(
        padding: padding ?? const EdgeInsets.all(16),
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        shrinkWrap: shrinkWrap,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }

  /// Refreshable GridView
  static RefreshableContent grid({
    required Future<void> Function() onRefresh,
    required SliverGridDelegate gridDelegate,
    required List<Widget> children,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    bool shrinkWrap = false,
    Key? key,
    Color? refreshIndicatorColor,
  }) {
    return RefreshableContent(
      key: key,
      onRefresh: onRefresh,
      refreshIndicatorColor: refreshIndicatorColor,
      child: GridView(
        padding: padding ?? const EdgeInsets.all(16),
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        shrinkWrap: shrinkWrap,
        gridDelegate: gridDelegate,
        children: children,
      ),
    );
  }

  /// Refreshable SingleChildScrollView
  static RefreshableContent scrollable({
    required Future<void> Function() onRefresh,
    required Widget child,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    Key? key,
    Color? refreshIndicatorColor,
  }) {
    return RefreshableContent(
      key: key,
      onRefresh: onRefresh,
      refreshIndicatorColor: refreshIndicatorColor,
      child: SingleChildScrollView(
        padding: padding ?? const EdgeInsets.all(16),
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        child: child,
      ),
    );
  }
}

/// Extension to easily add refresh to existing scrollable widgets
extension RefreshableExtension on Widget {
  /// Wrap this widget with RefreshIndicator for pull-to-refresh functionality
  Widget withRefresh({
    required Future<void> Function() onRefresh,
    Color? indicatorColor,
    Color? backgroundColor,
  }) {
    return RefreshableContent(
      onRefresh: onRefresh,
      refreshIndicatorColor: indicatorColor,
      refreshIndicatorBackgroundColor: backgroundColor,
      child: this,
    );
  }
}
