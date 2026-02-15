import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class DataCategoryCardWidget extends StatelessWidget {
  final String categoryName;
  final double cachedSizeMB;
  final DateTime? lastSyncTime;
  final String syncStatus;
  final int recordCount;
  final VoidCallback onSync;
  final VoidCallback onClearCache;
  final bool isOnline;

  const DataCategoryCardWidget({
    super.key,
    required this.categoryName,
    required this.cachedSizeMB,
    required this.lastSyncTime,
    required this.syncStatus,
    required this.recordCount,
    required this.onSync,
    required this.onClearCache,
    required this.isOnline,
  });

  Color _getSyncStatusColor() {
    switch (syncStatus) {
      case 'synced':
        if (lastSyncTime != null) {
          final hoursSinceSync = DateTime.now()
              .difference(lastSyncTime!)
              .inHours;
          if (hoursSinceSync < 1) {
            return const Color(0xFF2E7D32);
          } else if (hoursSinceSync < 24) {
            return const Color(0xFFF57C00);
          } else {
            return const Color(0xFFC62828);
          }
        }
        return const Color(0xFF2E7D32);
      case 'syncing':
        return const Color(0xFF1565C0);
      case 'offline':
        return Colors.grey;
      case 'error':
        return const Color(0xFFC62828);
      default:
        return Colors.grey;
    }
  }

  IconData _getSyncStatusIcon() {
    switch (syncStatus) {
      case 'synced':
        return Icons.check_circle;
      case 'syncing':
        return Icons.sync;
      case 'offline':
        return Icons.cloud_off;
      case 'error':
        return Icons.error_outline;
      default:
        return Icons.help_outline;
    }
  }

  String _getSyncStatusText() {
    switch (syncStatus) {
      case 'synced':
        if (lastSyncTime != null) {
          final hoursSinceSync = DateTime.now()
              .difference(lastSyncTime!)
              .inHours;
          if (hoursSinceSync < 1) {
            return 'Fresh';
          } else if (hoursSinceSync < 24) {
            return 'Stale';
          } else {
            return 'Old';
          }
        }
        return 'Synced';
      case 'syncing':
        return 'Syncing';
      case 'offline':
        return 'Offline';
      case 'error':
        return 'Failed';
      default:
        return 'Unknown';
    }
  }

  String _getTimeSinceSync() {
    if (lastSyncTime == null) return 'Never';

    final now = DateTime.now();
    final difference = now.difference(lastSyncTime!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  IconData _getCategoryIcon() {
    switch (categoryName) {
      case 'Dashboard':
        return Icons.dashboard;
      case 'Map':
        return Icons.map;
      case 'Catch Log':
        return Icons.edit_note;
      default:
        return Icons.storage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _getSyncStatusColor();
    final statusIcon = _getSyncStatusIcon();
    final statusText = _getSyncStatusText();
    final timeSinceSync = _getTimeSinceSync();
    final categoryIcon = _getCategoryIcon();

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: theme.colorScheme.outline.withAlpha(51)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Icon(categoryIcon, color: colorScheme.primary, size: 24),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$recordCount records',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withAlpha(179),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    SizedBox(width: 1.w),
                    Text(
                      statusText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Divider(height: 1, color: theme.colorScheme.outline.withAlpha(51)),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cached Size',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withAlpha(179),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    '${cachedSizeMB.toStringAsFixed(1)} MB',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Last Sync',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withAlpha(179),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    timeSinceSync,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: syncStatus == 'syncing' || !isOnline
                      ? null
                      : onSync,
                  icon: Icon(
                    syncStatus == 'syncing' ? Icons.sync : Icons.refresh,
                    size: 18,
                  ),
                  label: Text(syncStatus == 'syncing' ? 'Syncing...' : 'Sync'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 1.2.h),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: cachedSizeMB > 0 ? onClearCache : null,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Clear'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error.withAlpha(128)),
                    padding: EdgeInsets.symmetric(vertical: 1.2.h),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
