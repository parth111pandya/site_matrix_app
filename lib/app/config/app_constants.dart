class AppConstants {
  AppConstants._();

  static const String appName = 'SiteMatrix';
  static const String appVersion = '1.0.0';

  // Geofencing
  static const double geofenceRadiusMeters = 500.0;

  // AI Pipeline
  static const String aiEndpoint = '/api/v1/extract-billboard';
  static const int aiRequestTimeoutSeconds = 30;

  // Sync
  static const int syncIntervalMinutes = 5;
  static const int maxOfflineRecords = 1000;

  // Pagination
  static const int defaultPageSize = 20;

  // Map
  static const double defaultMapZoom = 13.0;
  static const double routeMapZoom = 10.0;

  // Hive / Isar box names (legacy reference keys)
  static const String pendingSyncBox = 'pending_sync';

  // Supabase table names
  static const String companiesTable = 'companies';
  static const String projectsTable = 'projects';
  static const String contactsTable = 'contacts';
  static const String interactionLogsTable = 'interaction_logs';
  static const String tasksTable = 'tasks';
  static const String usersTable = 'users';
}
