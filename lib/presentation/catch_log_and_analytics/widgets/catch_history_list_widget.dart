import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CatchHistoryListWidget extends StatelessWidget {
  final List<Map<String, dynamic>> catchHistory;
  final Function(Map<String, dynamic>) onEdit;
  final Function(int) onDelete;
  final Function(Map<String, dynamic>) onShare;

  const CatchHistoryListWidget({
    super.key,
    required this.catchHistory,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (catchHistory.isEmpty) {
      return Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.dividerColor, width: 1),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: 'fishing',
              color: theme.colorScheme.onSurfaceVariant,
              size: 64,
            ),
            SizedBox(height: 2.h),
            Text(
              'No catches logged yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Start logging your catches to track your performance',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catch History',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: catchHistory.length,
          separatorBuilder: (context, index) => SizedBox(height: 2.h),
          itemBuilder: (context, index) {
            final catchData = catchHistory[index];
            return Slidable(
              key: ValueKey(catchData["id"]),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (context) => onShare(catchData),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    icon: Icons.share,
                    label: 'Share',
                  ),
                  SlidableAction(
                    onPressed: (context) => onDelete(catchData["id"] as int),
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    icon: Icons.delete,
                    label: 'Delete',
                  ),
                ],
              ),
              child: _buildCatchCard(context, catchData),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCatchCard(BuildContext context, Map<String, dynamic> catchData) {
    final theme = Theme.of(context);
    final zoneColor = catchData["zone"] == "High"
        ? Colors.green
        : catchData["zone"] == "Medium"
        ? Colors.orange
        : Colors.red;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (catchData["photo"] != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              child: CustomImageWidget(
                imageUrl: catchData["photo"] as String,
                width: double.infinity,
                height: 25.h,
                fit: BoxFit.cover,
                semanticLabel: catchData["semanticLabel"] as String,
              ),
            ),
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${catchData["species"]} (${catchData["speciesMalayalam"]})',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            '${catchData["weight"]} kg',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: zoneColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${catchData["zone"]} Zone',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: zoneColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildInfoRow(
                  context,
                  icon: 'access_time',
                  label: DateFormat(
                    'dd/MM/yyyy hh:mm a',
                  ).format(catchData["time"] as DateTime),
                ),
                SizedBox(height: 1.h),
                _buildInfoRow(
                  context,
                  icon: 'location_on',
                  label: catchData["locationName"] as String,
                ),
                SizedBox(height: 1.h),
                _buildInfoRow(
                  context,
                  icon: 'phishing',
                  label: 'Bait: ${catchData["bait"]}',
                ),
                SizedBox(height: 1.h),
                _buildInfoRow(
                  context,
                  icon: 'water',
                  label: 'Depth: ${catchData["depth"]} m',
                ),
                SizedBox(height: 1.h),
                _buildInfoRow(
                  context,
                  icon: 'local_gas_station',
                  label: 'Fuel: ${catchData["fuelUsed"]} L',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required String icon,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CustomIconWidget(
          iconName: icon,
          color: theme.colorScheme.onSurfaceVariant,
          size: 16,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
