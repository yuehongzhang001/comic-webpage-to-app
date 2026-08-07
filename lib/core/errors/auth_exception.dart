/// Thrown by [AuthRepository]/[SyncRepository] when the backend rejects a
/// request. Wraps the server's `{error: "code"}` body into a user-facing
/// message, following the same pattern as [ComicParseException].
class AuthException implements Exception {
  const AuthException(this.code);

  final String code;

  String get userMessage => switch (code) {
        'invalid_email' => '邮箱格式不正确',
        'password_too_short' => '密码至少需要8位',
        'email_taken' => '该邮箱已被注册',
        'invalid_credentials' => '邮箱或密码错误',
        'unauthorized' => '登录已失效，请重新登录',
        _ => '网络错误，请稍后重试',
      };

  @override
  String toString() => 'AuthException: $code';
}
