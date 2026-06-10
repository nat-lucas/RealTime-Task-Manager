import 'package:dio/dio.dart';

import '../models/task.dart';

/// Result of a cloud fetch: either a list of tasks, or a "not found" marker.
sealed class FetchResult {
  const FetchResult();
}

/// The room exists and returned [tasks].
class FetchOk extends FetchResult {
  const FetchOk(this.tasks);

  /// Tasks currently stored in the cloud room.
  final List<Task> tasks;
}

/// The room does not exist yet (HTTP 404).
class FetchNotFound extends FetchResult {
  const FetchNotFound();
}

/// Thin client over the shared kvdb.io bucket used for room sync.
///
/// Each room maps to a single key `{roomCode}_tasks` holding a JSON array of
/// tasks. The same bucket is used by the Android app, so payloads must keep
/// camelCase field names.
class SyncApi {
  /// Creates a client; inject a custom [dio] in tests.
  SyncApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: _baseUrl,
              connectTimeout: _timeout,
              receiveTimeout: _timeout,
              sendTimeout: _timeout,
              validateStatus: (status) =>
                  status != null && (status < 400 || status == 404),
            ),
          );

  static const String _baseUrl = 'https://kvdb.io/t_sync_qzvwpx/';
  static const Duration _timeout = Duration(seconds: 15);

  final Dio _dio;

  /// Fetches the tasks stored in [roomCode]'s bucket key.
  ///
  /// Returns [FetchNotFound] on HTTP 404 (room not yet created) and throws
  /// on any other transport or server failure.
  Future<FetchResult> getTasks(String roomCode) async {
    final response = await _dio.get<dynamic>('${roomCode}_tasks');
    if (response.statusCode == 404) {
      return const FetchNotFound();
    }
    final data = response.data;
    if (data == null || (data is String && data.isEmpty)) {
      return const FetchOk(<Task>[]);
    }
    final list = data is List ? data : <dynamic>[];
    final tasks = list
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => Task.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
    return FetchOk(tasks);
  }

  /// Replaces the bucket contents for [roomCode] with [tasks].
  Future<void> saveTasks(String roomCode, List<Task> tasks) async {
    await _dio.put<dynamic>(
      '${roomCode}_tasks',
      data: tasks.map((t) => t.toJson()).toList(growable: false),
      options: Options(
        contentType: 'application/json',
        responseType: ResponseType.plain,
      ),
    );
  }
}
