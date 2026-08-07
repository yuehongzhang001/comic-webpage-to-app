import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the sync backend's JWT (and the associated account email) in the
/// platform keychain/keystore. Never stored via `shared_preferences` — it's
/// a credential.
class SecureTokenStorage {
  SecureTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'sync_auth_jwt';
  static const _emailKey = 'sync_auth_email';
  static const _lastSyncKey = 'sync_last_synced_at_millis';

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<String?> readEmail() => _storage.read(key: _emailKey);

  Future<void> writeSession(String token, String email) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _emailKey, value: email);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
  }

  Future<int?> readLastSyncMillis() async {
    final value = await _storage.read(key: _lastSyncKey);
    return value == null ? null : int.tryParse(value);
  }

  Future<void> writeLastSyncMillis(int millis) {
    return _storage.write(key: _lastSyncKey, value: millis.toString());
  }
}
