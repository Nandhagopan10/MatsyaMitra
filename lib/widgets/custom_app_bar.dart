import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom app bar widget for marine prediction app.
/// Implements Maritime Functional Minimalism with clear visual hierarchy
/// and high contrast for outdoor visibility.
///
/// Features:
/// - Consistent branding across all screens
/// - Large touch targets for action buttons (48dp minimum)
/// - Optional sync status indicator
/// - Support for both leading and trailing actions
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Title text displayed in the app bar
  final String title;

  /// Optional leading widget (typically back button or menu)
  final Widget? leading;

  /// Optional list of action widgets
  final List<Widget>? actions;

  /// Whether to show sync status indicator
  final bool showSyncStatus;

  /// Sync status (true = synced, false = syncing, null = offline)
  final bool? syncStatus;

  /// Whether to center the title
  final bool centerTitle;

  /// Custom background color (defaults to theme primary color)
  final Color? backgroundColor;

  /// Custom foreground color (defaults to theme onPrimary color)
  final Color? foregroundColor;

  /// Elevation of the app bar
  final double elevation;

  const CustomAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.showSyncStatus = false,
    this.syncStatus,
    this.centerTitle = false,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveBackgroundColor = backgroundColor ?? colorScheme.primary;
    final effectiveForegroundColor = foregroundColor ?? colorScheme.onPrimary;

    // Build actions list with optional sync indicator
    List<Widget> effectiveActions = [];

    if (showSyncStatus) {
      effectiveActions.add(_buildSyncIndicator(effectiveForegroundColor));
    }

    if (actions != null) {
      effectiveActions.addAll(actions!);
    }

    return AppBar(
      title: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          color: effectiveForegroundColor,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.15,
        ),
      ),
      leading: leading,
      actions: effectiveActions.isNotEmpty ? effectiveActions : null,
      centerTitle: centerTitle,
      backgroundColor: effectiveBackgroundColor,
      foregroundColor: effectiveForegroundColor,
      elevation: elevation,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            effectiveBackgroundColor.computeLuminance() > 0.5
            ? Brightness.dark
            : Brightness.light,
        statusBarBrightness: effectiveBackgroundColor.computeLuminance() > 0.5
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }

  /// Builds sync status indicator widget
  Widget _buildSyncIndicator(Color foregroundColor) {
    IconData iconData;
    String tooltip;

    if (syncStatus == null) {
      iconData = Icons.cloud_off_outlined;
      tooltip = 'Offline mode';
    } else if (syncStatus == true) {
      iconData = Icons.cloud_done_outlined;
      tooltip = 'Data synced';
    } else {
      iconData = Icons.cloud_sync_outlined;
      tooltip = 'Syncing data...';
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Center(
        child: Tooltip(
          message: tooltip,
          child: Icon(
            iconData,
            size: 24,
            color: foregroundColor.withValues(alpha: 0.87),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Factory constructors for common app bar configurations

extension CustomAppBarFactory on CustomAppBar {
  /// Creates app bar for dashboard screen
  static CustomAppBar dashboard({
    required BuildContext context,
    bool showSyncStatus = true,
    bool? syncStatus,
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'Marine Forecast',
      showSyncStatus: showSyncStatus,
      syncStatus: syncStatus,
      actions: actions,
    );
  }

  /// Creates app bar for map screen with full-screen toggle
  static CustomAppBar map({
    required BuildContext context,
    required VoidCallback onFullScreenToggle,
    bool isFullScreen = false,
    bool showSyncStatus = true,
    bool? syncStatus,
  }) {
    return CustomAppBar(
      title: 'Fishing Zones',
      showSyncStatus: showSyncStatus,
      syncStatus: syncStatus,
      actions: [
        IconButton(
          icon: Icon(
            isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
            size: 24,
          ),
          tooltip: isFullScreen ? 'Exit full screen' : 'Enter full screen',
          onPressed: onFullScreenToggle,
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        ),
      ],
    );
  }

  /// Creates app bar for catch log screen
  static CustomAppBar catchLog({
    required BuildContext context,
    required VoidCallback onAddCatch,
    bool showSyncStatus = true,
    bool? syncStatus,
  }) {
    return CustomAppBar(
      title: 'Catch Log',
      showSyncStatus: showSyncStatus,
      syncStatus: syncStatus,
      actions: [
        IconButton(
          icon: const Icon(Icons.add, size: 24),
          tooltip: 'Add new catch',
          onPressed: onAddCatch,
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        ),
      ],
    );
  }

  /// Creates app bar with back button for detail screens
  static CustomAppBar detail({
    required BuildContext context,
    required String title,
    List<Widget>? actions,
    bool showSyncStatus = false,
    bool? syncStatus,
  }) {
    return CustomAppBar(
      title: title,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, size: 24),
        tooltip: 'Back',
        onPressed: () => Navigator.of(context).pop(),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
      showSyncStatus: showSyncStatus,
      syncStatus: syncStatus,
      actions: actions,
    );
  }
}
