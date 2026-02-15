import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Map Controls Widget
/// Provides floating controls for map interaction
/// Includes bathymetric layer toggle, zone filters, and location centering
class MapControlsWidget extends StatelessWidget {
  final bool showBathymetricLayer;
  final String selectedZoneFilter;
  final VoidCallback onToggleBathymetric;
  final Function(String) onFilterChange;
  final VoidCallback onCenterLocation;

  const MapControlsWidget({
    super.key,
    required this.showBathymetricLayer,
    required this.selectedZoneFilter,
    required this.onToggleBathymetric,
    required this.onFilterChange,
    required this.onCenterLocation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bathymetric layer toggle
        _buildControlButton(
          theme,
          icon: showBathymetricLayer ? 'layers_clear' : 'layers',
          tooltip: showBathymetricLayer
              ? 'Hide depth layer'
              : 'Show depth layer',
          onPressed: onToggleBathymetric,
          isActive: showBathymetricLayer,
        ),
        SizedBox(height: 1.h),

        // Zone filter dropdown
        _buildFilterButton(theme),
        SizedBox(height: 1.h),

        // Center on location
        _buildControlButton(
          theme,
          icon: 'my_location',
          tooltip: 'Center on my location',
          onPressed: onCenterLocation,
        ),
      ],
    );
  }

  /// Build control button
  Widget _buildControlButton(
    ThemeData theme, {
    required String icon,
    required String tooltip,
    required VoidCallback onPressed,
    bool isActive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isActive
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: CustomIconWidget(
          iconName: icon,
          color: isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface,
          size: 24,
        ),
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.all(3.w),
        constraints: BoxConstraints(minWidth: 12.w, minHeight: 6.h),
      ),
    );
  }

  /// Build filter dropdown button
  Widget _buildFilterButton(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: PopupMenuButton<String>(
        icon: CustomIconWidget(
          iconName: 'filter_list',
          color: theme.colorScheme.onSurface,
          size: 24,
        ),
        tooltip: 'Filter zones',
        onSelected: onFilterChange,
        padding: EdgeInsets.all(3.w),
        constraints: BoxConstraints(minWidth: 12.w, minHeight: 6.h),
        itemBuilder: (context) => [
          _buildFilterItem(theme, 'all', 'All Zones'),
          _buildFilterItem(theme, 'High', 'High Availability'),
          _buildFilterItem(theme, 'Medium', 'Medium Availability'),
          _buildFilterItem(theme, 'Low', 'Low Availability'),
        ],
      ),
    );
  }

  /// Build filter menu item
  PopupMenuItem<String> _buildFilterItem(
    ThemeData theme,
    String value,
    String label,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          if (selectedZoneFilter == value)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CustomIconWidget(
                iconName: 'check',
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: selectedZoneFilter == value
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
