import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Zone Detail Bottom Sheet Widget
/// Displays detailed information about selected fishing zone
/// Optimized for outdoor visibility with high contrast colors
class ZoneDetailSheetWidget extends StatelessWidget {
  final Map<String, dynamic> zone;

  const ZoneDetailSheetWidget({super.key, required this.zone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 12.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.3,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: 2.h),

              // Zone name and availability
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      zone["name"] as String,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: (zone["color"] as Color).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: zone["color"] as Color,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      zone["availability"] as String,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: zone["color"] as Color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),

              // Probability indicator
              _buildProbabilityIndicator(theme),
              SizedBox(height: 3.h),

              // Environmental conditions
              Text(
                'Environmental Conditions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'water_drop',
                'Sea Temperature',
                zone["seaTemp"] as String,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'cloud',
                'Weather',
                zone["weather"] as String,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'waves',
                'Tide Level',
                zone["tideLevel"] as String,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'nightlight',
                'Moon Phase',
                zone["moonPhase"] as String,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'straighten',
                'Depth Range',
                zone["depth"] as String,
              ),
              SizedBox(height: 3.h),

              // Best fishing time
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'schedule',
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Best Fishing Time',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      zone["bestTime"] as String,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: CustomIconWidget(
                        iconName: 'close',
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                      label: const Text('Close'),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.of(
                          context,
                          rootNavigator: true,
                        ).pushNamed('/catch-log-and-analytics');
                      },
                      icon: CustomIconWidget(
                        iconName: 'add',
                        color: theme.colorScheme.onPrimary,
                        size: 20,
                      ),
                      label: const Text('Log Catch'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build probability indicator with visual bar
  Widget _buildProbabilityIndicator(ThemeData theme) {
    final probability = zone["probability"] as int;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fish Availability',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$probability%',
              style: theme.textTheme.titleLarge?.copyWith(
                color: zone["color"] as Color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: probability / 100,
            minHeight: 1.5.h,
            backgroundColor: theme.colorScheme.onSurfaceVariant.withValues(
              alpha: 0.2,
            ),
            valueColor: AlwaysStoppedAnimation<Color>(zone["color"] as Color),
          ),
        ),
      ],
    );
  }

  /// Build condition row with icon and text
  Widget _buildConditionRow(
    ThemeData theme,
    String iconName,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: iconName,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
