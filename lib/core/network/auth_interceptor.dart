import 'package:dio/dio.dart';

import '../auth/token_storage.dart';

/// Attaches the stored sync JWT to every outgoing request to the backend.
///
/// There is no refresh token, so a 401 is simply propagated — callers (auth
/// repository / sync repository) treat it as "the session is no longer
/// valid" and clear the stored token.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final SecureTokenStorage _tokenStorage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
