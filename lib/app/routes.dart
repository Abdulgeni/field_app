/// Route paths, in one place so screens never hard-code strings.
abstract final class AppRoutes {
  static const String home = '/';
  static const String review = '/review';
  static const String history = '/history';
  static const String map = '/map';
  static const String offlineMaps = '/map/offline';
  static String form(String formId) => '/forms/$formId';
  static String newRecord(String formId) => '/forms/$formId/records/new';
  static String record(String formId, String recordId) =>
      '/forms/$formId/records/$recordId';
}
