import 'package:flutter/material.dart';

/// Custom bottom navigation bar widget for marine prediction app.
/// Implements Maritime Functional Minimalism with large touch targets
/// optimized for one-handed operation in challenging maritime conditions.
///
/// Features:
/// - 48dp minimum touch targets for wet hands/glove usage
/// - High contrast icons for sunlight visibility
/// - Fixed type for consistent layout
/// - Parameterized for reusability across different implementations
class CustomBottomBar extends StatelessWidget {
  /// Current selected index
  final int currentIndex;

  /// Callback when navigation item is tapped
  final Function(int) onTap;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: theme.textTheme.bodySmall?.color,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      elevation: 8.0,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
      ),
      items: [
        BottomNavigationBarItem(
          icon: const Padding(
            padding: EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.dashboard_outlined, size: 24),
          ),
          activeIcon: Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.dashboard, size: 24, color: colorScheme.primary),
          ),
          label: 'Dashboard',
          tooltip: 'View daily forecast and zone predictions',
        ),
        BottomNavigationBarItem(
          icon: const Padding(
            padding: EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.map_outlined, size: 24),
          ),
          activeIcon: Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.map, size: 24, color: colorScheme.primary),
          ),
          label: 'Map',
          tooltip: 'Explore interactive fishing zones',
        ),
        BottomNavigationBarItem(
          icon: const Padding(
            padding: EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.edit_note_outlined, size: 24),
          ),
          activeIcon: Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Icon(Icons.edit_note, size: 24, color: colorScheme.primary),
          ),
          label: 'Catch Log',
          tooltip: 'Record and view catch history',
        ),
      ],
    );
  }
}
