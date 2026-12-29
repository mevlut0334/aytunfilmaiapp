import 'api.dart';

/// Arayüz metinleri sunucudan gelir, ekranlara elle yazılmaz.
class Texts {
  static Map<String, String> _values = {};

  static Future<void> load(Api api) async {
    final response = await api.dio.get('/translations');

    _values = Map<String, String>.from(response.data['data']);
  }

  /// Metin panelde girilmemişse anahtarın kendisi görünür.
  static String get(String key) => _values[key] ?? key;
}