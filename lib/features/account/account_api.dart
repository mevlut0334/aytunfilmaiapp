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