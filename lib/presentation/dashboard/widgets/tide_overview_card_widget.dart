import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TideOverviewCardWidget extends StatelessWidget {
  final Map<String, dynamic> tideData;
  final bool isMalayalam;

  const TideOverviewCardWidget({
    super.key,
    required this.tideData,
    required this.isMalayalam,
  });

  String _getTideLevelLabel(String level) {
    if (isMalayalam) {
      switch (level) {
        case 'rising':
          return 'വേലിയേറ്റം';
        case 'falling':
          return 'വേലിയിറക്കം';
        case 'high':
          return 'ഉയർന്ന വേലിയേറ്റം';
        case 'low':
          return 'താഴ്ന്ന വേലിയേറ്റം';
        default:
          return 'അജ്ഞാതം';
      }
    } else {
      switch (level) {
        case 'rising':
          return 'Rising';
        case 'falling':
          return 'Falling';
        case 'high':
          return 'High Tide';
        case 'low':
          return 'Low Tide';
        default:
          return 'Unknown';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentLevel = tideData['currentLevel'] as String;
    final currentHeight = tideData['currentHeight'] as double;
    final nextHigh = tideData['nextHigh'] as Map<String, dynamic>;
    final nextLow = tideData['nextLow'] as Map<String, dynamic>;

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
                  iconName: 'water',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 2.w),
                Text(
                  isMalayalam ? 'വേലിയേറ്റ വിവരം' : 'Tide Overview',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.2),
                    theme.colorScheme.primary.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMalayalam ? 'നിലവിലെ വേലിയേറ്റം' : 'Current Tide',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Text(
                        _getTideLevelLabel(currentLevel),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 0.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${currentHeight}m',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 1.5.h),
            Row(
              children: [
                Expanded(
                  child: _buildTidePrediction(
                    theme,
                    icon: 'arrow_upward',
                    label: isMalayalam
                        ? 'അടുത്ത ഉയർന്ന വേലിയേറ്റം'
                        : 'Next High',
                    time: nextHigh['time'] as String,
                    height: nextHigh['height'] as double,
                    isHigh: true,
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildTidePrediction(
                    theme,
                    icon: 'arrow_downward',
                    label: isMalayalam
                        ? 'അടുത്ത താഴ്ന്ന വേലിയേറ്റം'
                        : 'Next Low',
                    time: nextLow['time'] as String,
                    height: nextLow['height'] as double,
                    isHigh: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTidePrediction(
    ThemeData theme, {
    required String icon,
    required String label,
    required String time,
    required double height,
    required bool isHigh,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isHigh
            ? const Color(0xFF2E7D32).withValues(alpha: 0.1)
            : const Color(0xFFC62828).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHigh
              ? const Color(0xFF2E7D32).withValues(alpha: 0.3)
              : const Color(0xFFC62828).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: isHigh ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
            size: 20,
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 9.sp,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            time,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            '${height}m',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
