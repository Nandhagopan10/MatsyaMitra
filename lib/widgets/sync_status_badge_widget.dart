import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

enum SyncStatus { synced, syncing, offline, error }

class SyncStatusBadgeWidget extends StatefulWidget {
  final SyncStatus status;
  final DateTime? lastSyncTime;
  final VoidCallback? onTap;
  final String? errorMessage;

  const SyncStatusBadgeWidget({
    super.key,
    required this.status,
    this.lastSyncTime,
    this.onTap,
    this.errorMessage,
  });

  @override
  State<SyncStatusBadgeWidget> createState() => _SyncStatusBadgeWidgetState();
}

class _SyncStatusBadgeWidgetState extends State<SyncStatusBadgeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    if (widget.status == SyncStatus.syncing) {
      _animationController.repeat();
    }
  }

  @override
  void didUpdateWidget(SyncStatusBadgeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == SyncStatus.syncing) {
      _animationController.repeat();
    } else {
      _animationController.stop();
    }

    if (widget.status != SyncStatus.error) {
      _isRetrying = false;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getStatusColor() {
    switch (widget.status) {
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.offline:
        return Colors.grey;
      case SyncStatus.error:
        return Colors.red;
    }
  }

  IconData _getStatusIcon() {
    switch (widget.status) {
      case SyncStatus.synced:
        return Icons.check_circle;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.offline:
        return Icons.cloud_off;
      case SyncStatus.error:
        return Icons.error_outline;
    }
  }

  String _getStatusText() {
    switch (widget.status) {
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.syncing:
        return 'Syncing...';
      case SyncStatus.offline:
        return 'Offline';
      case SyncStatus.error:
        return 'Sync Failed';
    }
  }

  String _getTimeSinceSync() {
    if (widget.lastSyncTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(widget.lastSyncTime!);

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

  Future<void> _handleRetry() async {
    if (widget.onTap == null || _isRetrying) return;

    setState(() => _isRetrying = true);
    widget.onTap!();

    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final statusIcon = _getStatusIcon();
    final statusText = _getStatusText();
    final timeSinceSync = _getTimeSinceSync();

    if (widget.status == SyncStatus.error) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: statusColor.withAlpha(26),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: statusColor.withAlpha(77), width: 1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, color: statusColor, size: 16.sp),
                SizedBox(width: 1.5.w),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.5.h),
            Text(
              widget.errorMessage ??
                  'Unable to sync data. Please check your connection.',
              style: TextStyle(
                color: statusColor.withAlpha(204),
                fontSize: 10.sp,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 1.h),
            GestureDetector(
              onTap: _handleRetry,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.6.h),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isRetrying)
                      SizedBox(
                        width: 12.sp,
                        height: 12.sp,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    else
                      Icon(Icons.refresh, color: Colors.white, size: 12.sp),
                    SizedBox(width: 1.w),
                    Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.8.h),
        decoration: BoxDecoration(
          color: statusColor.withAlpha(26),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: statusColor.withAlpha(77), width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.status == SyncStatus.syncing
                ? RotationTransition(
                    turns: _animationController,
                    child: Icon(statusIcon, color: statusColor, size: 14.sp),
                  )
                : Icon(statusIcon, color: statusColor, size: 14.sp),
            SizedBox(width: 1.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (timeSinceSync.isNotEmpty)
                  Text(
                    timeSinceSync,
                    style: TextStyle(
                      color: statusColor.withAlpha(179),
                      fontSize: 10.sp,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
