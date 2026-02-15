import 'package:flutter/material.dart';
import '../presentation/interactive_zone_map/interactive_zone_map.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/catch_log_and_analytics/catch_log_and_analytics.dart';
import '../presentation/offline_data_manager/offline_data_manager.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String interactiveZoneMap = '/interactive-zone-map';
  static const String dashboard = '/dashboard';
  static const String catchLogAndAnalytics = '/catch-log-and-analytics';
  static const String offlineDataManager = '/offline-data-manager';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const Dashboard(),
    interactiveZoneMap: (context) => const InteractiveZoneMap(),
    dashboard: (context) => const Dashboard(),
    catchLogAndAnalytics: (context) => const CatchLogAndAnalytics(),
    offlineDataManager: (context) => const OfflineDataManager(),
    // TODO: Add your other routes here
  };
}
