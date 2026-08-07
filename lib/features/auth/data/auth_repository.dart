import 'dart:async';

import 'package:dio/dio.dart';

import '../../../core/auth/token_storage.dart';
import '../../../core/errors/auth_exception.dart';

/// Talks to the webtoapp-sync backend's `/auth/*` routes and persists the
/// resulting session. Plain class (no StateNotifier), matching
/// [ComicRepository]'s style — UI watches [authStateChanges] via
/// `authStateProvider` instead.
class AuthRepository {
  AuthRepository(this._dio, this._tokenStorage);

  final Dio _dio;
  final SecureTokenStorage _tokenStorage;
  final _authStateController = StreamController<bool>.broadcast();

  /// Emits `true`/`false` whenever login/register/logout changes the
  /// session. Does not emit an initial value — combine with
  /// [isLoggedIn] for the current state (see `authStateProvider`).
  Stream<bool> get authStateChanges => _authStateController.stream;

  Future<void> register(String email, String password) async {
    final response = await _post('/auth/register', email, password);
    await _tokenStorage.writeSession(
      response.data['token'] as String,
      response.data['email'] as String,
    );
    _authStateController.add(true);
  }

  Future<void> login(String email, String password) async {
    final response = await _post('/auth/login', email, password);
    await _tokenStorage.writeSession(
      response.data['token'] as String,
      response.data['email'] as String,
    );
    _authStateController.add(true);
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    _authStateController.add(false);
  }

  Future<bool> isLoggedIn() async => (await _tokenStorage.readToken()) != null;

  Future<String?> currentEmail() => _tokenStorage.readEmail();

  Future<Response<dynamic>> _post(
    String path,
    String email,
    String password,
  ) async {
    try {
      return await _dio.post(path, data: {'email': email, 'password': password});
    } on DioException catch (e) {
      final code = e.response?.data is Map ? e.response?.data['error'] as String? : null;
      throw AuthException(code ?? 'network_error');
    }
  }

  void dispose() => _authStateController.close();
}
