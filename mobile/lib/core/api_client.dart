/// Dio setup: base URL, JWT header and friendly errors.
library;

import 'package:dio/dio.dart';

/// Why a request failed, in a form the UI can translate.
enum ApiErrorKind { offline, unauthorized, validation, notReady, server }

class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.status, this.code});

  final ApiErrorKind kind;
  final String message;
  final int? status;
  final String? code;

  /// True when cached data is a reasonable answer instead of an error.
  bool get isTransient => kind == ApiErrorKind.offline || kind == ApiErrorKind.server || kind == ApiErrorKind.notReady;

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    if (response == null) {
      return const ApiException(ApiErrorKind.offline, 'Cannot reach the server.');
    }
    final status = response.statusCode ?? 0;
    var message = 'Request failed ($status).';
    String? code;
    final data = response.data;
    if (data is Map && data['error'] is Map) {
      message = (data['error']['message'] as String?) ?? message;
      code = data['error']['code'] as String?;
    }
    final kind = switch (status) {
      401 => ApiErrorKind.unauthorized,
      503 => ApiErrorKind.notReady,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.validation,
    };
    return ApiException(kind, message, status: status, code: code);
  }

  @override
  String toString() => message;
}

class ApiInterceptor extends Interceptor {
  ApiInterceptor({required this.token, required this.onUnauthorized});

  final String? Function() token;
  final void Function() onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final value = token();
    if (value != null && !options.path.contains('/auth/login') && !options.path.contains('/auth/register')) {
      options.headers['Authorization'] = 'Bearer $value';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A wrong password also answers 401; only an expired session should log out.
    if (err.response?.statusCode == 401 && !err.requestOptions.path.contains('/auth/')) {
      onUnauthorized();
    }
    handler.next(err);
  }
}

String normaliseBaseUrl(String url) {
  var value = url.trim();
  if (value.isEmpty) return value;
  if (!value.contains('://')) value = 'http://$value';
  while (value.endsWith('/')) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

/// [language] is sent as Accept-Language, so server messages come back in it.
Dio buildDio(String baseUrl, ApiInterceptor interceptor, {String language = 'en'}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${normaliseBaseUrl(baseUrl)}/api/v1',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 45),
      contentType: Headers.jsonContentType,
      headers: {'Accept-Language': language},
    ),
  );
  dio.interceptors.add(interceptor);
  return dio;
}
