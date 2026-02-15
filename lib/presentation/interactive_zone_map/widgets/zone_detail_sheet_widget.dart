import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../../services/weather_service.dart';
import '../../../../services/tide_service.dart';

/// Zone Detail Bottom Sheet Widget
/// Displays detailed information about selected fishing zone
/// Optimized for outdoor visibility with high contrast colors
class ZoneDetailSheetWidget extends StatefulWidget {
  final Map<String, dynamic> zone;

  const ZoneDetailSheetWidget({super.key, required this.zone});

  @override
  State<ZoneDetailSheetWidget> createState() => _ZoneDetailSheetWidgetState();
}

class _ZoneDetailSheetWidgetState extends State<ZoneDetailSheetWidget> {
  String _seaTemp = '';
  String _weather = '';
  String _tide = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchLiveData();
  }

  Future<void> _fetchLiveData() async {
    // compute center lat/lng from coordinates
    try {
      final coords = widget.zone['coordinates'] as List<dynamic>?;
      double lat = 0, lng = 0;
      if (coords != null && coords.isNotEmpty) {
        for (var c in coords) {
          lat += (c as dynamic).latitude as double;
          lng += (c as dynamic).longitude as double;
        }
        lat = lat / coords.length;
        lng = lng / coords.length;
      } else {
        lat = 8.38;
        lng = 76.98;
      }

      final weatherSvc = WeatherService();
      final tideSvc = TideService();

      final weather = await weatherSvc.fetchCurrentWeather(lat, lng);
      final tide = await tideSvc.fetchTideSummary(lat, lng);

      if (mounted) {
        setState(() {
          _seaTemp = weather?['temp'] != null
              ? '${weather!['temp']} °C'
              : (widget.zone['seaTemp'] as String? ?? 'N/A');
          _weather =
              weather?['description'] ??
              (widget.zone['weather'] as String? ?? 'N/A');
          _tide = tide ?? (widget.zone['tideLevel'] as String? ?? 'N/A');
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _seaTemp = widget.zone['seaTemp'] as String? ?? 'N/A';
          _weather = widget.zone['weather'] as String? ?? 'N/A';
          _tide = widget.zone['tideLevel'] as String? ?? 'N/A';
          _loading = false;
        });
      }
    }
  }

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
                      widget.zone["name"] as String,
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
                      color: (widget.zone["color"] as Color).withValues(
                        alpha: 0.2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.zone["color"] as Color,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      widget.zone["availability"] as String,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: widget.zone["color"] as Color,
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
                _loading ? 'Loading...' : _seaTemp,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'cloud',
                'Weather',
                _loading ? 'Loading...' : _weather,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'waves',
                'Tide Level',
                _loading ? 'Loading...' : _tide,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'nightlight',
                'Moon Phase',
                widget.zone["moonPhase"] as String,
              ),
              SizedBox(height: 1.h),
              _buildConditionRow(
                theme,
                'straighten',
                'Depth Range',
                widget.zone["depth"] as String,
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
                      widget.zone["bestTime"] as String,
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
    final probability = widget.zone["probability"] as int;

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
                color: widget.zone["color"] as Color,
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
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.zone["color"] as Color,
            ),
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
