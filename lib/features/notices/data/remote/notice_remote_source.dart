import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/dto/notice_dto.dart';
import 'package:notice_101/features/notices/data/remote/api_paths.dart';

/// Thin HTTP client for the notices API. Throws [DioException] on failure;
/// the repository turns those into domain failures.
class NoticeRemoteSource {
  const NoticeRemoteSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({required bool unreadOnly}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiPaths.notices,
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<ReadStateResponseDto> markRead(String id) =>
      _postReadState(ApiPaths.read(id));

  Future<ReadStateResponseDto> markUnread(String id) =>
      _postReadState(ApiPaths.unread(id));

  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>(ApiPaths.readAll);
    return MarkAllReadResponseDto.fromJson(response.data!).updated;
  }

  Future<ReadStateResponseDto> _postReadState(String path) async {
    final response = await _dio.post<Map<String, dynamic>>(path);
    return ReadStateResponseDto.fromJson(response.data!);
  }
}
