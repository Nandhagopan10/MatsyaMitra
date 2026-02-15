import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../widgets/sync_status_badge_widget.dart';
import './widgets/analytics_overview_widget.dart';
import './widgets/catch_entry_form_widget.dart';
import './widgets/catch_history_list_widget.dart';
import './widgets/monthly_performance_chart_widget.dart';
import './widgets/productive_zones_widget.dart';

class CatchLogAndAnalytics extends StatefulWidget {
  const CatchLogAndAnalytics({super.key});

  @override
  State<CatchLogAndAnalytics> createState() => _CatchLogAndAnalyticsState();
}

class _CatchLogAndAnalyticsState extends State<CatchLogAndAnalytics>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentBottomNavIndex = 2;
  bool _isSyncing = false;
  bool _isOnline = true;
  SyncStatus _syncStatus = SyncStatus.synced;
  DateTime _lastSyncTime = DateTime.now().subtract(const Duration(minutes: 2));

  final List<Map<String, dynamic>> _catchHistory = [
    {
      "id": 1,
      "species": "Mackerel",
      "speciesMalayalam": "അയല",
      "weight": 12.5,
      "time": DateTime(2026, 2, 14, 6, 30),
      "bait": "Small fish",
      "depth": 15.0,
      "location": {"lat": 8.3833, "lng": 76.9833},
      "locationName": "Vizhinjam Coast",
      "photo": "https://images.unsplash.com/photo-1626064280188-3572e249a084",
      "semanticLabel":
          "Fresh mackerel fish with silver-blue scales lying on ice",
      "zone": "High",
      "fuelUsed": 8.5,
    },
    {
      "id": 2,
      "species": "Sardine",
      "speciesMalayalam": "മത്തി",
      "weight": 8.3,
      "time": DateTime(2026, 2, 13, 7, 15),
      "bait": "Plankton net",
      "depth": 10.0,
      "location": {"lat": 8.4167, "lng": 76.9667},
      "locationName": "Varkala Waters",
      "photo": "https://images.unsplash.com/photo-1680633478688-df7bdc6b4084",
      "semanticLabel":
          "Group of silver sardines arranged in a pile showing their distinctive scales",
      "zone": "Medium",
      "fuelUsed": 6.2,
    },
    {
      "id": 3,
      "species": "Tuna",
      "speciesMalayalam": "ചൂര",
      "weight": 25.0,
      "time": DateTime(2026, 2, 12, 5, 45),
      "bait": "Live bait",
      "depth": 20.0,
      "location": {"lat": 8.3500, "lng": 77.0000},
      "locationName": "Deep Sea Zone",
      "photo":
          "https://img.rocket.new/generatedImages/rocket_gen_img_1b4051afd-1765516721122.png",
      "semanticLabel":
          "Large yellowfin tuna with distinctive yellow fins and streamlined body",
      "zone": "High",
      "fuelUsed": 12.0,
    },
  ];

  final Map<String, dynamic> _analyticsData = {
    "totalCatchWeight": 45.8,
    "successRate": 78.5,
    "mostProductiveZone": "Vizhinjam Coast",
    "totalFuelSavings": 450.0,
    "monthlyData": [
      {"month": "Jan", "weight": 120.5, "catches": 15},
      {"month": "Feb", "weight": 45.8, "catches": 3},
    ],
    "topSpecies": [
      {"name": "Mackerel", "malayalam": "അയല", "count": 8, "weight": 98.5},
      {"name": "Sardine", "malayalam": "മത്തി", "count": 12, "weight": 85.3},
      {"name": "Tuna", "malayalam": "ചൂര", "count": 3, "weight": 75.0},
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkConnectivity();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _isOnline = true;
      });
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isSyncing = true;
      _syncStatus = SyncStatus.syncing;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isSyncing = false;
        _syncStatus = SyncStatus.synced;
        _lastSyncTime = DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Data synced successfully'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed('/dashboard');
        break;
      case 1:
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed('/interactive-zone-map');
        break;
      case 2:
        break;
    }
  }

  void _handleAddCatch() {
    _tabController.animateTo(0);
  }

  void _handleCatchSubmit(Map<String, dynamic> catchData) {
    setState(() {
      _catchHistory.insert(0, {"id": _catchHistory.length + 1, ...catchData});
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Catch logged successfully!'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () {
            _tabController.animateTo(1);
          },
        ),
      ),
    );
  }

  void _handleEditCatch(Map<String, dynamic> catchData) {
    final index = _catchHistory.indexWhere(
      (item) => item["id"] == catchData["id"],
    );
    if (index != -1) {
      setState(() {
        _catchHistory[index] = catchData;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Catch updated successfully'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleDeleteCatch(int catchId) {
    setState(() {
      _catchHistory.removeWhere((item) => item["id"] == catchId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Catch deleted'),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleShareCatch(Map<String, dynamic> catchData) async {
    final String shareText =
        '''
  🎣 Catch Log Entry
  Species: ${catchData["species"]} (${catchData["speciesMalayalam"]})
  Weight: ${catchData["weight"]} kg
  Location: ${catchData["locationName"]}
  Time: ${DateFormat('dd/MM/yyyy hh:mm a').format(catchData["time"])}
  Zone: ${catchData["zone"]}
  Bait: ${catchData["bait"]}
  Depth: ${catchData["depth"]} m

  Logged via MatsyaMitra
    ''';

    try {
      await Share.share(shareText);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to share catch'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _handleZoneNavigation(String zoneName) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamed('/interactive-zone-map');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Catch Log',
        showSyncStatus: true,
        syncStatus: _isOnline ? !_isSyncing : null,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: Center(
              child: SyncStatusBadgeWidget(
                status: _syncStatus,
                lastSyncTime: _lastSyncTime,
                onTap: _handleRefresh,
              ),
            ),
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'add_circle_outline',
              color: theme.colorScheme.onPrimary,
              size: 24,
            ),
            tooltip: 'Add new catch',
            onPressed: _handleAddCatch,
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.dividerColor, width: 1),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelColor: theme.colorScheme.onPrimary,
                  unselectedLabelColor: theme.colorScheme.onSurface,
                  labelStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: theme.textTheme.titleMedium,
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'edit_note',
                            color: _tabController.index == 0
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          const Text('Log Catch'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'analytics',
                            color: _tabController.index == 1
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          const Text('My Analytics'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    CatchEntryFormWidget(onSubmit: _handleCatchSubmit),
                    RefreshIndicator(
                      onRefresh: _handleRefresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnalyticsOverviewWidget(
                              analyticsData: _analyticsData,
                            ),
                            SizedBox(height: 2.h),
                            MonthlyPerformanceChartWidget(
                              monthlyData:
                                  (_analyticsData["monthlyData"] as List)
                                      .map(
                                        (item) => item as Map<String, dynamic>,
                                      )
                                      .toList(),
                            ),
                            SizedBox(height: 2.h),
                            ProductiveZonesWidget(
                              topSpecies: (_analyticsData["topSpecies"] as List)
                                  .map((item) => item as Map<String, dynamic>)
                                  .toList(),
                              mostProductiveZone:
                                  _analyticsData["mostProductiveZone"]
                                      as String,
                              onZoneTap: _handleZoneNavigation,
                            ),
                            SizedBox(height: 2.h),
                            CatchHistoryListWidget(
                              catchHistory: _catchHistory,
                              onEdit: _handleEditCatch,
                              onDelete: _handleDeleteCatch,
                              onShare: _handleShareCatch,
                            ),
                            SizedBox(height: 2.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Bottom navigation is provided by the Dashboard shell; do not
      // include a second bottom bar here to avoid duplicate controls.
    );
  }
}
