/// Endpoints of the notices API (answered by the mock adapter).
abstract final class ApiPaths {
  static const String notices = '/notices';
  static const String readAll = '/notices/read-all';

  static String read(String id) => '/notices/$id/read';
  static String unread(String id) => '/notices/$id/unread';
}
