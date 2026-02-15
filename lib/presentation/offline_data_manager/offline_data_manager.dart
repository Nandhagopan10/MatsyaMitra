import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/custom_app_bar.dart';
import './widgets/data_category_card_widget.dart';
import './widgets/storage_usage_header_widget.dart';

class OfflineDataManager extends StatefulWidget {
  const OfflineDataManager({super.key});

  @override
  State<OfflineDataManager> createState() => _OfflineDataManagerState();
}

class _OfflineDataManagerState extends State<OfflineDataManager> {
  bool _isLoading = false;
  bool _isOnline = true;
  double _totalStorageUsedMB = 47.3;
  final double _totalStorageAvailableMB = 500.0;

  final Map<String, dynamic> _dashboardData = {
    "cachedSizeMB": 12.5,
    "lastSyncTime": DateTime.now().subtract(const Duration(minutes: 5)),
    "syncStatus": "synced",
    "recordCount": 145,
  };

  final Map<String, dynamic> _mapData = {
    "cachedSizeMB": 28.8,
    "lastSyncTime": DateTime.now().subtract(const Duration(hours: 2)),
    "syncStatus": "synced",
    "recordCount": 342,
  };

  final Map<String, dynamic> _catchLogData = {
    "cachedSizeMB": 6.0,
    "lastSyncTime": DateTime.now().subtract(const Duration(minutes: 15)),
    "syncStatus": "synced",
    "recordCount": 87,
  };

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    setState(() {
      _isOnline = true;
    });
  }

  Future<void> _refreshAllData() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _dashboardData["lastSyncTime"] = DateTime.now();
        _mapData["lastSyncTime"] = DateTime.now();
        _catchLogData["lastSyncTime"] = DateTime.now();
        _dashboardData["syncStatus"] = "synced";
        _mapData["syncStatus"] = "synced";
        _catchLogData["syncStatus"] = "synced";
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data refreshed successfully'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _syncCategory(String category) async {
    setState(() {
      if (category == 'Dashboard') {
        _dashboardData["syncStatus"] = "syncing";
      } else if (category == 'Map') {
        _mapData["syncStatus"] = "syncing";
      } else if (category == 'Catch Log') {
        _catchLogData["syncStatus"] = "syncing";
      }
    });

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        if (category == 'Dashboard') {
          _dashboardData["lastSyncTime"] = DateTime.now();
          _dashboardData["syncStatus"] = "synced";
        } else if (category == 'Map') {
          _mapData["lastSyncTime"] = DateTime.now();
          _mapData["syncStatus"] = "synced";
        } else if (category == 'Catch Log') {
          _catchLogData["lastSyncTime"] = DateTime.now();
          _catchLogData["syncStatus"] = "synced";
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$category data synced successfully'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _clearCategoryCache(String category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear $category Cache?'),
        content: Text(
          'This will remove all cached $category data. You can re-sync when online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        if (category == 'Dashboard') {
          _totalStorageUsedMB -= _dashboardData["cachedSizeMB"];
          _dashboardData["cachedSizeMB"] = 0.0;
          _dashboardData["recordCount"] = 0;
        } else if (category == 'Map') {
          _totalStorageUsedMB -= _mapData["cachedSizeMB"];
          _mapData["cachedSizeMB"] = 0.0;
          _mapData["recordCount"] = 0;
        } else if (category == 'Catch Log') {
          _totalStorageUsedMB -= _catchLogData["cachedSizeMB"];
          _catchLogData["cachedSizeMB"] = 0.0;
          _catchLogData["recordCount"] = 0;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$category cache cleared'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _clearAllCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Cache?'),
        content: const Text(
          'This will remove all cached data from Dashboard, Map, and Catch Log. You can re-sync when online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _totalStorageUsedMB = 0.0;
        _dashboardData["cachedSizeMB"] = 0.0;
        _dashboardData["recordCount"] = 0;
        _mapData["cachedSizeMB"] = 0.0;
        _mapData["recordCount"] = 0;
        _catchLogData["cachedSizeMB"] = 0.0;
        _catchLogData["recordCount"] = 0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All cache cleared successfully'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final storagePercentage =
        (_totalStorageUsedMB / _totalStorageAvailableMB) * 100;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Offline Data Manager',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAllData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StorageUsageHeaderWidget(
                totalStorageUsedMB: _totalStorageUsedMB,
                totalStorageAvailableMB: _totalStorageAvailableMB,
                storagePercentage: storagePercentage,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Icon(
                    _isOnline ? Icons.cloud_done : Icons.cloud_off,
                    size: 20,
                    color: _isOnline ? Colors.green : Colors.grey,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    _isOnline ? 'Online' : 'Offline',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _isOnline ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              Text(
                'Data Categories',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.5.h),
              DataCategoryCardWidget(
                categoryName: 'Dashboard',
                cachedSizeMB: _dashboardData["cachedSizeMB"],
                lastSyncTime: _dashboardData["lastSyncTime"],
                syncStatus: _dashboardData["syncStatus"],
                recordCount: _dashboardData["recordCount"],
                onSync: () => _syncCategory('Dashboard'),
                onClearCache: () => _clearCategoryCache('Dashboard'),
                isOnline: _isOnline,
              ),
              SizedBox(height: 2.h),
              DataCategoryCardWidget(
                categoryName: 'Map',
                cachedSizeMB: _mapData["cachedSizeMB"],
                lastSyncTime: _mapData["lastSyncTime"],
                syncStatus: _mapData["syncStatus"],
                recordCount: _mapData["recordCount"],
                onSync: () => _syncCategory('Map'),
                onClearCache: () => _clearCategoryCache('Map'),
                isOnline: _isOnline,
              ),
              SizedBox(height: 2.h),
              DataCategoryCardWidget(
                categoryName: 'Catch Log',
                cachedSizeMB: _catchLogData["cachedSizeMB"],
                lastSyncTime: _catchLogData["lastSyncTime"],
                syncStatus: _catchLogData["syncStatus"],
                recordCount: _catchLogData["recordCount"],
                onSync: () => _syncCategory('Catch Log'),
                onClearCache: () => _clearCategoryCache('Catch Log'),
                isOnline: _isOnline,
              ),
              SizedBox(height: 3.h),
              if (storagePercentage > 20)
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF57C00).withAlpha(26),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(
                      color: const Color(0xFFF57C00).withAlpha(77),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFFF57C00),
                        size: 20,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          'Storage optimization recommended. Consider clearing unused cache.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFF57C00),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (storagePercentage > 20) SizedBox(height: 3.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _clearAllCache,
                  icon: const Icon(Icons.delete_sweep),
                  label: const Text('Clear All Cache'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
