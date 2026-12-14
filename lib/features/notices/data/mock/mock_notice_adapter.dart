import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/remote/api_paths.dart';

/// Dio adapter that answers notices API calls locally, like a real server would:
/// with a delay, JSON bodies, HTTP status codes and network errors.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this._server,
    required this._isOnline,
    required this._consumeLoadFailure,
    required this._consumeSaveFailure,
    this.loadDelay = MockApiConfig.loadDelay,
    this.saveDelay = MockApiConfig.saveDelay,
  });

  final MockNoticeServer _server;
  final Future<bool> Function() _isOnline;
  final bool Function() _consumeLoadFailure;
  final bool Function() _consumeSaveFailure;
  final Duration loadDelay;
  final Duration saveDelay;

  static final RegExp _readStatePath = RegExp(
    r'^/notices/([^/]+)/(read|unread)$',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Offline: fail fast, the same way a real request would.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final isLoad = options.method.toUpperCase() == 'GET';
    // Read the debug switch when the request starts, so it fails exactly once.
    final forcedFailure = isLoad
        ? _consumeLoadFailure()
        : _consumeSaveFailure();

    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);

    if (forcedFailure) {
      return _json(503, {'error': 'service_unavailable'});
    }
    return _route(options);
  }

  Future<ResponseBody> _route(RequestOptions options) async {
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (method == 'GET' && path == ApiPaths.notices) {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final body = await _server.listNotices(unreadOnly: unreadOnly);
      // EMPTY STATE DEMO: comment out the line above and uncomment the line below.
      // final body = {'server_time': DateTime.now().toUtc().toIso8601String(), 'notices': <Object>[]};
      return _json(200, body);
    }

    if (method == 'POST' && path == ApiPaths.readAll) {
      final updated = await _server.markAllRead();
      return _json(200, {'updated': updated});
    }

    final match = _readStatePath.firstMatch(path);
    if (method == 'POST' && match != null) {
      final result = await _server.setReadState(
        match.group(1)!,
        isRead: match.group(2) == 'read',
      );
      return result == null
          ? _json(404, {'error': 'notice_not_found'})
          : _json(200, result);
    }

    return _json(404, {'error': 'not_found'});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
