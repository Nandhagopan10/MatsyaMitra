import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class StorageUsageHeaderWidget extends StatelessWidget {
  final double totalStorageUsedMB;
  final double totalStorageAvailableMB;
  final double storagePercentage;

  const StorageUsageHeaderWidget({
    super.key,
    required this.totalStorageUsedMB,
    required this.totalStorageAvailableMB,
    required this.storagePercentage,
  });

  Color _getStorageColor() {
    if (storagePercentage < 50) {
      return const Color(0xFF2E7D32);
    } else if (storagePercentage < 80) {
      return const Color(0xFFF57C00);
    } else {
      return const Color(0xFFC62828);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storageColor = _getStorageColor();

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: theme.colorScheme.outline.withAlpha(51)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Storage Usage',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: storageColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Text(
                  '${storagePercentage.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: storageColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Icon(Icons.storage, size: 32, color: storageColor),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${totalStorageUsedMB.toStringAsFixed(1)} MB',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: storageColor,
                      ),
                    ),
                    Text(
                      'of ${totalStorageAvailableMB.toStringAsFixed(0)} MB available',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withAlpha(179),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: LinearProgressIndicator(
              value: storagePercentage / 100,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(storageColor),
            ),
          ),
        ],
      ),
    );
  }
}
