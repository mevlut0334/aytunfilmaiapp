import 'dart:ui';

import 'package:dio/dio.dart';

import 'config.dart';
import 'storage.dart';

/// Sunucuya giden bütün istekler buradan geçer.
class Api {
  Api(this._storage) {
    dio.interceptors.add(InterceptorsWrapper(onRequest: _onRequest));
  }

  final AppStorage _storage;

  /// Seçili dil. İlk açılışta cihazın dili kullanılır.
  String language = PlatformDispatcher.instance.locale.toLanguageTag();

  final dio = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiUrl}/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Accept': 'application/json',
        'X-App-Slug': AppConfig.appSlug,
      },
    ),
  );

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['Accept-Language'] = language;

    final token = await _storage.token();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}