abstract final class AppRoutes {
  static const String home = '/';
  static const String review = '/review';
  static const String history = '/history';
  static String form(String formId) => '/forms/$formId';
  static String newRecord(String formId) => '/forms/$formId/records/new';
  static String record(String formId, String recordId) =>
      '/forms/$formId/records/$recordId';
}
