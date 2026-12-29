import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Cihaz kimliği ve oturum token'ı güvenli alanda tutulur.
class AppStorage {
  static const _deviceIdKey = 'device_id';
  static const _tokenKey = 'token';

  final _storage = const FlutterSecureStorage();

  /// İlk açılışta üretilir, sonra hep aynısı döner.
  Future<String> deviceId() async {
    var id = await _storage.read(key: _deviceIdKey);

    if (id == null) {
      id = const Uuid().v4();
      await _storage.write(key: _deviceIdKey, value: id);
    }

    return id;
  }

  Future<String?> token() => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}