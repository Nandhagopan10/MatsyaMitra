import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class WeatherOverviewCardWidget extends StatelessWidget {
  final Map<String, dynamic> weatherData;
  final bool isMalayalam;

  const WeatherOverviewCardWidget({
    super.key,
    required this.weatherData,
    required this.isMalayalam,
  });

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
                  iconName: 'wb_sunny',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 2.w),
                Text(
                  isMalayalam ? 'കാലാവസ്ഥ വിവരം' : 'Weather Overview',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: _buildWeatherMetric(
                    theme,
                    icon: 'air',
                    value:
                        '${weatherData['windSpeed']} ${isMalayalam ? 'കി.മീ/മണി' : 'km/h'}',
                    label: isMalayalam ? 'കാറ്റിന്റെ വേഗത' : 'Wind Speed',
                    subtitle: weatherData['windDirection'] as String,
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildWeatherMetric(
                    theme,
                    icon: 'waves',
                    value: '${weatherData['waveHeight']}m',
                    label: isMalayalam ? 'തിരമാല ഉയരം' : 'Wave Height',
                    subtitle: isMalayalam ? 'ശാന്തം' : 'Calm',
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.5.h),
            Row(
              children: [
                Expanded(
                  child: _buildWeatherMetric(
                    theme,
                    icon: 'thermostat',
                    value: '${weatherData['seaTemp']}°C',
                    label: isMalayalam ? 'കടൽ താപനില' : 'Sea Temp',
                    subtitle: isMalayalam ? 'അനുയോജ്യം' : 'Optimal',
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildWeatherMetric(
                    theme,
                    icon: 'visibility',
                    value:
                        '${weatherData['visibility']} ${isMalayalam ? 'കി.മീ' : 'km'}',
                    label: isMalayalam ? 'ദൃശ്യപരത' : 'Visibility',
                    subtitle: isMalayalam ? 'നല്ലത്' : 'Good',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherMetric(
    ThemeData theme, {
    required String icon,
    required String value,
    required String label,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: theme.colorScheme.primary,
            size: 28,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 9.sp,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 0.5.h),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.3.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 8.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
