import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class BestZoneCardWidget extends StatelessWidget {
  final Map<String, dynamic> zoneData;
  final bool isMalayalam;

  const BestZoneCardWidget({
    super.key,
    required this.zoneData,
    required this.isMalayalam,
  });

  Color _getZoneColor(String zoneType, ThemeData theme) {
    switch (zoneType) {
      case 'high':
        return const Color(0xFF2E7D32);
      case 'medium':
        return const Color(0xFFF57C00);
      case 'low':
        return const Color(0xFFC62828);
      default:
        return theme.colorScheme.primary;
    }
  }

  String _getZoneLabel(String zoneType) {
    if (isMalayalam) {
      switch (zoneType) {
        case 'high':
          return 'ഉയർന്ന സാധ്യത';
        case 'medium':
          return 'ഇടത്തരം സാധ്യത';
        case 'low':
          return 'കുറഞ്ഞ സാധ്യത';
        default:
          return 'അജ്ഞാതം';
      }
    } else {
      switch (zoneType) {
        case 'high':
          return 'High Probability';
        case 'medium':
          return 'Medium Probability';
        case 'low':
          return 'Low Probability';
        default:
          return 'Unknown';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final zoneColor = _getZoneColor(zoneData['zoneType'] as String, theme);
    final probability = zoneData['probability'] as int;
    final zoneName = zoneData['zoneName'] as String;
    final distance = zoneData['distance'] as double;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [zoneColor, zoneColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: zoneColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'star',
                  color: Colors.white,
                  size: 24,
                ),
                SizedBox(width: 2.w),
                Text(
                  isMalayalam ? 'ഇന്നത്തെ മികച്ച മേഖല' : 'Today\'s Best Zone',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$probability%',
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 48.sp,
                    height: 1,
                  ),
                ),
                SizedBox(width: 2.w),
                Padding(
                  padding: EdgeInsets.only(bottom: 1.h),
                  child: Text(
                    _getZoneLabel(zoneData['zoneType'] as String),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'location_on',
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    zoneName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  CustomIconWidget(
                    iconName: 'directions_boat',
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    '${distance.toStringAsFixed(1)} ${isMalayalam ? 'കി.മീ' : 'km'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    theme,
                    icon: 'thermostat',
                    label: '${zoneData['seaTemp']}°C',
                    subtitle: isMalayalam ? 'കടൽ താപനില' : 'Sea Temp',
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildInfoChip(
                    theme,
                    icon: 'air',
                    label:
                        '${zoneData['windSpeed']} ${isMalayalam ? 'കി.മീ/മണി' : 'km/h'}',
                    subtitle: isMalayalam ? 'കാറ്റ്' : 'Wind',
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildInfoChip(
                    theme,
                    icon: 'waves',
                    label: '${zoneData['waveHeight']}m',
                    subtitle: isMalayalam ? 'തിരമാല' : 'Waves',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    ThemeData theme, {
    required String icon,
    required String label,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          CustomIconWidget(iconName: icon, color: Colors.white, size: 20),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 9.sp,
            ),
          ),
        ],
      ),
    );
  }
}
