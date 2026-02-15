import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/sync_status_badge_widget.dart';
import './widgets/best_zone_card_widget.dart';
import './widgets/bite_window_timeline_widget.dart';
import './widgets/quick_action_buttons_widget.dart';
import './widgets/tide_overview_card_widget.dart';
import './widgets/weather_overview_card_widget.dart';

class DashboardInitialPage extends StatefulWidget {
  const DashboardInitialPage({super.key});

  @override
  State<DashboardInitialPage> createState() => _DashboardInitialPageState();
}

class _DashboardInitialPageState extends State<DashboardInitialPage> {
  bool _isLoading = false;
  final bool _isOffline = false;
  String _lastUpdated = '2026-02-14 06:30 AM';
  final String _currentLocation = 'Vizhinjam';
  bool _isMalayalam = false;
  SyncStatus _syncStatus = SyncStatus.synced;
  DateTime _lastSyncTime = DateTime.now().subtract(const Duration(minutes: 5));

  final Map<String, dynamic> _todaysBestZone = {
    "zoneName": "Zone A-12",
    "probability": 85,
    "zoneType": "high",
    "distance": 8.5,
    "coordinates": {"lat": 8.3803, "lng": 76.9894},
    "seaTemp": 28.5,
    "windSpeed": 12,
    "waveHeight": 1.2,
  };

  final List<Map<String, dynamic>> _biteWindows = [
    {
      "startTime": "05:30 AM",
      "endTime": "07:30 AM",
      "intensity": "peak",
      "tidePhase": "rising",
      "moonPhase": "waxing_gibbous",
    },
    {
      "startTime": "11:00 AM",
      "endTime": "01:00 PM",
      "intensity": "moderate",
      "tidePhase": "high",
      "moonPhase": "waxing_gibbous",
    },
    {
      "startTime": "05:00 PM",
      "endTime": "07:00 PM",
      "intensity": "peak",
      "tidePhase": "falling",
      "moonPhase": "waxing_gibbous",
    },
  ];

  final Map<String, dynamic> _weatherData = {
    "windSpeed": 12,
    "windDirection": "NW",
    "waveHeight": 1.2,
    "seaTemp": 28.5,
    "visibility": 8,
    "cloudCover": 30,
  };

  final Map<String, dynamic> _tideData = {
    "currentLevel": "rising",
    "currentHeight": 1.8,
    "nextHigh": {"time": "02:45 PM", "height": 2.4},
    "nextLow": {"time": "08:30 PM", "height": 0.6},
  };

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _syncStatus = SyncStatus.syncing;
    });
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
      _syncStatus = SyncStatus.synced;
      _lastSyncTime = DateTime.now();
      _lastUpdated =
          '2026-02-14 ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}';
    });
  }

  void _toggleLanguage() {
    setState(() => _isMalayalam = !_isMalayalam);
  }

  void _showQuickCatchEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildQuickCatchModal(),
    );
  }

  Widget _buildQuickCatchModal() {
    final theme = Theme.of(context);
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              _isMalayalam ? 'പിടിച്ച മീൻ രേഖപ്പെടുത്തുക' : 'Quick Catch Entry',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        labelText: _isMalayalam ? 'മീൻ ഇനം' : 'Species',
                        prefixIcon: CustomIconWidget(
                          iconName: 'phishing',
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    TextField(
                      decoration: InputDecoration(
                        labelText: _isMalayalam ? 'ഭാരം (കിലോ)' : 'Weight (kg)',
                        prefixIcon: CustomIconWidget(
                          iconName: 'scale',
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 2.h),
                    TextField(
                      decoration: InputDecoration(
                        labelText: _isMalayalam
                            ? 'ഉപയോഗിച്ച ചൂണ്ട'
                            : 'Bait Used',
                        prefixIcon: CustomIconWidget(
                          iconName: 'bug_report',
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    SizedBox(
                      width: double.infinity,
                      height: 6.h,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          _isMalayalam ? 'സംരക്ഷിക്കുക' : 'Save Catch',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isMalayalam ? 'ഡാഷ്‌ബോർഡ്' : 'Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2.0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  Navigator.pushNamed(context, AppRoutes.profile);
                  break;
                case 'community':
                  Navigator.pushNamed(context, AppRoutes.communityInsights);
                  break;
                case 'settings':
                  Navigator.pushNamed(context, AppRoutes.settings);
                  break;
                case 'offline':
                  Navigator.pushNamed(context, AppRoutes.offlineDataManager);
                  break;
                case 'language':
                  _toggleLanguage();
                  break;
                case 'refresh':
                  _refreshData();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'profile', child: Text('Profile')),
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
              const PopupMenuItem(value: 'community', child: Text('Community')),
              const PopupMenuItem(
                value: 'offline',
                child: Text('Offline Data Manager'),
              ),
              PopupMenuItem(
                value: 'language',
                child: Text(_isMalayalam ? 'Switch to English' : 'മലയാളം'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'refresh', child: Text('Refresh')),
            ],
          ),
        ],
      ),
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
          child: Column(
            children: [
              _buildHeader(theme),
              SizedBox(height: 2.h),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshData,
                  child: _isLoading
                      ? _buildLoadingState(theme)
                      : SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BestZoneCardWidget(
                                zoneData: _todaysBestZone,
                                isMalayalam: _isMalayalam,
                              ),
                              SizedBox(height: 2.h),
                              BiteWindowTimelineWidget(
                                biteWindows: _biteWindows,
                                isMalayalam: _isMalayalam,
                              ),
                              SizedBox(height: 2.h),
                              WeatherOverviewCardWidget(
                                weatherData: _weatherData,
                                isMalayalam: _isMalayalam,
                              ),
                              SizedBox(height: 2.h),
                              TideOverviewCardWidget(
                                tideData: _tideData,
                                isMalayalam: _isMalayalam,
                              ),
                              SizedBox(height: 2.h),
                              QuickActionButtonsWidget(
                                isMalayalam: _isMalayalam,
                              ),
                              SizedBox(height: 2.h),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showQuickCatchEntry,
        icon: CustomIconWidget(
          iconName: 'add',
          color: theme.colorScheme.onPrimary,
          size: 24,
        ),
        label: Text(
          _isMalayalam ? 'പിടിച്ച മീൻ' : 'Log Catch',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'location_on',
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    _currentLocation,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.5.h),
              SyncStatusBadgeWidget(
                status: _syncStatus,
                lastSyncTime: _lastSyncTime,
                onTap: _refreshData,
              ),
              if (_isOffline)
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'cloud_off',
                      color: theme.colorScheme.error,
                      size: 14,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      _isMalayalam ? 'ഓഫ്‌ലൈൻ മോഡ്' : 'Offline Mode',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              Text(
                '${_isMalayalam ? 'അവസാനം അപ്ഡേറ്റ് ചെയ്തത്' : 'Last updated'}: $_lastUpdated',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _toggleLanguage,
          icon: CustomIconWidget(
            iconName: 'language',
            color: theme.colorScheme.primary,
            size: 24,
          ),
          tooltip: _isMalayalam ? 'Switch to English' : 'മലയാളത്തിലേക്ക് മാറുക',
        ),
        IconButton(
          onPressed: _refreshData,
          icon: CustomIconWidget(
            iconName: 'refresh',
            color: theme.colorScheme.primary,
            size: 24,
          ),
          tooltip: _isMalayalam ? 'പുതുക്കുക' : 'Refresh',
        ),
      ],
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return ListView(
      children: [
        _buildSkeletonCard(theme, height: 20.h),
        SizedBox(height: 2.h),
        _buildSkeletonCard(theme, height: 25.h),
        SizedBox(height: 2.h),
        _buildSkeletonCard(theme, height: 15.h),
        SizedBox(height: 2.h),
        _buildSkeletonCard(theme, height: 15.h),
      ],
    );
  }

  Widget _buildSkeletonCard(ThemeData theme, {required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: CircularProgressIndicator(color: theme.colorScheme.primary),
      ),
    );
  }
}
