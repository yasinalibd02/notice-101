/// Everything that can go wrong in the notices feature, in words the UI can
/// turn into a friendly message. Raw errors never leave the data layer.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No connection, or the connection dropped or timed out.
final class NoticeNetworkFailure extends NoticeFailure {
  const NoticeNetworkFailure();

  @override
  String toString() => 'NoticeNetworkFailure';
}

/// The server answered with an error status.
final class NoticeServerFailure extends NoticeFailure {
  const NoticeServerFailure([this.statusCode]);

  final int? statusCode;

  @override
  String toString() => 'NoticeServerFailure($statusCode)';
}

/// Anything else, such as a response we could not parse.
final class NoticeUnknownFailure extends NoticeFailure {
  const NoticeUnknownFailure();

  @override
  String toString() => 'NoticeUnknownFailure';
}
