import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://yingcai.streetartist.top/api/v1',
);

@riverpod
FlutterSecureStorage secureStorage(Ref ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
}

@riverpod
Dio dio(Ref ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.addAll([
    _AuthInterceptor(storage, dio),
    _ErrorInterceptor(),
    // In debug mode only:
    // PrettyDioLogger(requestBody: true, responseBody: true),
  ]);

  return dio;
}

/// Unified API response wrapper
class ApiResponse<T> {
  final int code;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;

  const ApiResponse({
    required this.code,
    required this.message,
    this.data,
    this.meta,
  });

  bool get isSuccess => code == 200;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse(
      code: json['code'] as int,
      message: json['message'] as String,
      data: fromData != null && json['data'] != null
          ? fromData(json['data'])
          : null,
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }
}

/// Paginated response
class PagedData<T> {
  final List<T> items;
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;

  const PagedData({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory PagedData.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    final items = (json['items'] as List).map((e) => fromItem(e)).toList();
    final total = json['total'] as int;
    final page = json['page'] as int;
    final pageSize = json['pageSize'] as int;
    return PagedData(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
      hasMore: page * pageSize < total,
    );
  }
}

/// Auth interceptor — injects JWT and refreshes on 401
class _AuthInterceptor extends QueuedInterceptor {
  _AuthInterceptor(this._storage, this._dio);

  final FlutterSecureStorage _storage;
  final Dio _dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await _storage.read(key: 'refresh_token');
        if (refreshToken == null) {
          handler.next(err);
          return;
        }

        final response = await _dio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
          options: Options(extra: {'skipAuth': true}),
        );

        final newAccessToken = response.data['data']['accessToken'] as String;
        await _storage.write(key: 'access_token', value: newAccessToken);

        // Retry original request
        err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retried = await _dio.fetch(err.requestOptions);
        handler.resolve(retried);
        return;
      } catch (_) {
        // Clear tokens on refresh failure
        await _storage.deleteAll();
      }
    }
    handler.next(err);
  }
}

/// Error interceptor — normalizes API errors
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response != null) {
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('message')) {
        handler.next(
          err.copyWith(
            error: ApiException(
              message: data['message'] as String,
              code: data['code'] as int? ?? response.statusCode ?? 0,
            ),
          ),
        );
        return;
      }
    }
    handler.next(err);
  }
}

class ApiException implements Exception {
  final String message;
  final int code;

  const ApiException({required this.message, required this.code});

  @override
  String toString() => 'ApiException($code): $message';
}
