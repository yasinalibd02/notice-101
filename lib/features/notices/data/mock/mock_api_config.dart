/// Knobs for the fake notices API.
abstract final class MockApiConfig {
  /// Bundled seed data.
  static const String seedAsset = 'assets/mock/notices.json';

  /// How long a list load takes. The brief asks for 5 seconds so the
  /// skeleton is easy to see. Lower it for day-to-day work.
  static const Duration loadDelay = Duration(seconds: 5);

  /// How long a save (mark read / unread / all) takes. Shorter than a load,
  /// so the optimistic update and any rollback feel quick in a demo.
  static const Duration saveDelay = Duration(milliseconds: 800);
}
