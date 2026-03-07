import 'package:flutter/material.dart';
import '../presentation/interactive_zone_map/interactive_zone_map.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/catch_log_and_analytics/catch_log_and_analytics.dart';
import '../presentation/offline_data_manager/offline_data_manager.dart';
import '../presentation/profile/profile.dart';
import '../presentation/settings/settings.dart';
import '../presentation/community/community_insights.dart';
import '../presentation/splash/splash_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash';
  // Used by Splash to navigate into the normal app flow
  static const String initialAfterSplash = initial;
  static const String interactiveZoneMap = '/interactive-zone-map';
  static const String dashboard = '/dashboard';
  static const String catchLogAndAnalytics = '/catch-log-and-analytics';
  static const String offlineDataManager = '/offline-data-manager';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String communityInsights = '/community-insights';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const Dashboard(),
    splash: (context) => const SplashScreen(),
    interactiveZoneMap: (context) => const InteractiveZoneMap(),
    dashboard: (context) => const Dashboard(),
    catchLogAndAnalytics: (context) => const CatchLogAndAnalytics(),
    offlineDataManager: (context) => const OfflineDataManager(),
    profile: (context) => const ProfileScreen(),
    settings: (context) => const SettingsScreen(),
    communityInsights: (context) => const CommunityInsightsPage(),
    // TODO: Add your other routes here
  };
}
