import '../../core/api.dart';

/// Uygulamada seçilebilen bir dil.
class Language {
  const Language({required this.code, required this.name});

  final String code;
  final String name;

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }
}

class LanguageApi {
  LanguageApi(this._api);

  final Api _api;

  /// Seçili dil; ilk açılışta cihazın dili olabilir (ör. tr-TR).
  String get current => _api.language;

  /// Aktif diller; varsayılan dil en üstte.
  Future<List<Language>> languages() async {
    final response = await _api.dio.get('/languages');

    return (response.data['data'] as List)
        .map((item) => Language.fromJson(item))
        .toList();
  }

  /// Seçimi sunucuya kaydeder ve sonraki isteklerde kullanır.
  Future<void> select(String code) async {
    await _api.dio.put('/viewer/language', data: {'code': code});

    _api.language = code;
  }
}