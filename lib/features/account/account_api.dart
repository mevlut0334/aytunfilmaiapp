import 'package:dio/dio.dart';

import '../../core/api.dart';
import '../../core/storage.dart';

/// Sunucudaki izleyici: misafir ya da kayıtlı hesap.
class Viewer {
  const Viewer({required this.isGuest, this.email, this.language});

  factory Viewer.fromJson(Map<String, dynamic> json) => Viewer(
        isGuest: json['is_guest'] as bool,
        email: json['email'] as String?,
        language: json['language'] as String?,
      );

  final bool isGuest;
  final String? email;
  final String? language;
}

class AccountApi {
  AccountApi(this._api, this._storage);

  final Api _api;
  final AppStorage _storage;

  /// Kayıtlı oturum geçerliyse onu kullanır, değilse misafir girişi yapar.
  Future<Viewer> signIn() async {
    if (await _storage.token() != null) {
      try {
        final response = await _api.dio.get('/viewer/me');

        return Viewer.fromJson(response.data['data']);
      } on DioException catch (e) {
        if (e.response?.statusCode != 401) rethrow;

        await _storage.deleteToken();
      }
    }

    return _signInAsGuest();
  }

  /// Misafir kaydı hesaba dönüşür; token aynı kalır.
  Future<Viewer> register(String email, String password) async {
    final response = await _api.dio.post(
      '/viewer/register',
      data: {'email': email, 'password': password},
    );

    return Viewer.fromJson(response.data['data']['viewer']);
  }

  /// Mevcut hesaba giriş; misafirin puanı ve listesi hesaba taşınır.
  Future<Viewer> login(String email, String password) async {
    final response = await _api.dio.post(
      '/viewer/login',
      data: {'email': email, 'password': password},
    );
    final data = response.data['data'];

    await _storage.saveToken(data['token']);

    return Viewer.fromJson(data['viewer']);
  }

  /// Çıkıştan sonra yeni bir misafir oturumu açılır.
  Future<Viewer> logout() => _endSession(() => _api.dio.post('/viewer/logout'));

  /// Hesabı kalıcı olarak siler, sonra misafir oturumu açar.
  Future<Viewer> deleteAccount() =>
      _endSession(() => _api.dio.delete('/viewer/account'));

  Future<Viewer> _endSession(Future<Response> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      // Oturum başka cihazdaki girişle zaten kapanmış olabilir.
      if (e.response?.statusCode != 401) rethrow;
    }

    await _storage.deleteToken();

    return _signInAsGuest();
  }

  Future<Viewer> _signInAsGuest() async {
    final response = await _api.dio.post(
      '/viewer/guest',
      data: {'device_id': await _storage.deviceId()},
    );
    final data = response.data['data'];

    await _storage.saveToken(data['token']);

    return Viewer.fromJson(data['viewer']);
  }
}