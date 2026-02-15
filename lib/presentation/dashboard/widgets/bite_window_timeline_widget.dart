import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class BiteWindowTimelineWidget extends StatelessWidget {
  final List<Map<String, dynamic>> biteWindows;
  final bool isMalayalam;

  const BiteWindowTimelineWidget({
    super.key,
    required this.biteWindows,
    required this.isMalayalam,
  });

  Color _getIntensityColor(String intensity) {
    switch (intensity) {
      case 'peak':
        return const Color(0xFF2E7D32);
      case 'moderate':
        return const Color(0xFFF57C00);
      case 'low':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF757575);
    }
  }

  String _getIntensityLabel(String intensity) {
    if (isMalayalam) {
      switch (intensity) {
        case 'peak':
          return 'ഉയർന്ന സമയം';
        case 'moderate':
          return 'ഇടത്തരം';
        case 'low':
          return 'കുറഞ്ഞത്';
        default:
          return 'അജ്ഞാതം';
      }
    } else {
      switch (intensity) {
        case 'peak':
          return 'Peak Time';
        case 'moderate':
          return 'Moderate';
        case 'low':
          return 'Low';
        default:
          return 'Unknown';
      }
    }
  }

  IconData _getMoonPhaseIcon(String moonPhase) {
    switch (moonPhase) {
      case 'new_moon':
        return Icons.brightness_1;
      case 'waxing_crescent':
        return Icons.brightness_2;
      case 'first_quarter':
        return Icons.brightness_3;
      case 'waxing_gibbous':
        return Icons.brightness_4;
      case 'full_moon':
        return Icons.brightness_5;
      case 'waning_gibbous':
        return Icons.brightness_6;
      case 'last_quarter':
        return Icons.brightness_7;
      case 'waning_crescent':
        return Icons.brightness_2;
      default:
        return Icons.brightness_3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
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
                  isMalayalam ? 'മീൻ പിടിക്കാനുള്ള സമയം' : 'Best Fishing Times',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: biteWindows.length,
              separatorBuilder: (context, index) => SizedBox(height: 1.5.h),
              itemBuilder: (context, index) {
                final window = biteWindows[index];
                return _buildBiteWindowItem(theme, window);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiteWindowItem(ThemeData theme, Map<String, dynamic> window) {
    final intensity = window['intensity'] as String;
    final intensityColor = _getIntensityColor(intensity);
    final startTime = window['startTime'] as String;
    final endTime = window['endTime'] as String;
    final tidePhase = window['tidePhase'] as String;
    final moonPhase = window['moonPhase'] as String;

    return Container(
      decoration: BoxDecoration(
        color: intensityColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: intensityColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 8.h,
              decoration: BoxDecoration(
                color: intensityColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'access_time',
                        color: intensityColor,
                        size: 20,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '$startTime - $endTime',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: intensityColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getIntensityLabel(intensity),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 9.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'water',
                        color: theme.colorScheme.primary,
                        size: 16,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        isMalayalam
                            ? (tidePhase == 'rising'
                                  ? 'വേലിയേറ്റം'
                                  : tidePhase == 'falling'
                                  ? 'വേലിയിറക്കം'
                                  : 'ഉയർന്ന വേലിയേറ്റം')
                            : (tidePhase == 'rising'
                                  ? 'Rising Tide'
                                  : tidePhase == 'falling'
                                  ? 'Falling Tide'
                                  : 'High Tide'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        _getMoonPhaseIcon(moonPhase),
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        isMalayalam ? 'ചന്ദ്രൻ' : 'Moon',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
