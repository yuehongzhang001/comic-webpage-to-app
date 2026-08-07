import 'package:dio/dio.dart';

import 'api_config.dart';
import 'auth_interceptor.dart';

/// Dio instance for talking to the webtoapp-sync backend (auth + sync).
///
/// Kept entirely separate from [buildDioClient] in `dio_client.dart`, which
/// is tuned for scraping comic source sites and must not carry an
/// `Authorization` header meant for our own backend.
Dio buildSyncDioClient(AuthInterceptor authInterceptor) {
  return Dio(
    BaseOptions(
      baseUrl: syncApiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(authInterceptor);
}
