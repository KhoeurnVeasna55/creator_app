import 'dart:developer';
import 'dart:developer' as developer;
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:dio/dio.dart';

class ApiClient {
  static final Dio _dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          log(
            "[DIO] Request → ${options.method} ${options.uri}",
            name: "ApiClient",
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          log(
            "[DIO] Response ← ${response.statusCode} ${response.requestOptions.uri}",
            name: "ApiClient",
          );
          return handler.next(response);
        },
        onError: (error, handler) {
          log("[DIO] Error → ${error.message}", name: "ApiClient");
          return handler.next(error);
        },
      ),
    );
    // 1. Logging
    dio.interceptors.add(LoggingInterceptor());

    // 2. Auth Token
    dio.interceptors.add(AuthInterceptor());

    // ------ Retry Interceptor ------
    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        retries: 10,
        retryDelays: List.generate(
          10,
          (i) => Duration(milliseconds: 300 * (i + 1)),
        ),
        logPrint: (message) => log(message, name: "ApiClient"),
      ),
    );

    return dio;
  }

  static Dio get instance => _dio;
}

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retries;
  final List<Duration>? retryDelays;
  final Function(String)? logPrint;

  RetryInterceptor({
    required this.dio,
    this.retries = 3,
    this.retryDelays,
    this.logPrint,
  });

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    int retryCount = (options.extra["retry_count"] as int?) ?? 0;

    if (_shouldRetry(err) && retryCount < retries) {
      retryCount++;
      options.extra["retry_count"] = retryCount;

      final delay = retryDelays != null && retryDelays!.length >= retryCount
          ? retryDelays![retryCount - 1]
          : Duration(milliseconds: 300 * retryCount);

      logPrint?.call(
        "[Retry] Attempt $retryCount after ${delay.inMilliseconds}ms → ${options.uri}",
      );

      await Future.delayed(delay);

      try {
        final cloned = _cloneRequest(options);
        final response = await dio.fetch(cloned);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    return handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        (err.response?.statusCode == 502 || err.response?.statusCode == 503);
  }

  RequestOptions _cloneRequest(RequestOptions req) {
    return RequestOptions(
      method: req.method,
      path: req.path,
      data: req.data,
      queryParameters: req.queryParameters,
      headers: Map.from(req.headers),
      extra: Map.from(req.extra),
      baseUrl: req.baseUrl,
      connectTimeout: req.connectTimeout,
      receiveTimeout: req.receiveTimeout,
      sendTimeout: req.sendTimeout,
      responseType: req.responseType,
      onReceiveProgress: req.onReceiveProgress,
      onSendProgress: req.onSendProgress,
      cancelToken: req.cancelToken,
    );
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      "[ApiClient] [DIO] Request → ${options.method} ${options.uri}",
      name: "ApiClient",
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      "[ApiClient] [DIO] Response ← ${response.statusCode} ${response.requestOptions.uri}",
      name: "ApiClient",
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      "[ApiClient] [DIO] Error → ${err.message}",
      name: "ApiClient",
      error: err,
    );
    super.onError(err, handler);
  }
}
// lib/services/interceptors/auth_interceptor.dart

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = StorageService.getString("token");
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }
    super.onRequest(options, handler);
  }
}
