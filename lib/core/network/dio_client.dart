import 'package:dio/dio.dart';

import 'request_headers.dart';

/// Shared Dio instance for all HTTP page/API requests.
///
/// Every request goes through this client so timeouts and default headers
/// are enforced consistently — site adapters must never construct their own
/// [Dio] instance.
Dio buildDioClient() {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'User-Agent': defaultUserAgent,
        'Accept': 'text/html,application/json;q=0.9,*/*;q=0.8',
      },
    ),
  );
}
