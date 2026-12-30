import '../../core/api.dart';
import '../home/home_api.dart';
import '../list/list_api.dart';

class SearchApi {
  SearchApi(this._api);

  final Api _api;

  /// Adında aranan metin geçen diziler; en son eklenen en üstte.
  /// Sayfa yapısı Listem ile aynı olduğu için ListPage kullanılır.
  Future<ListPage> series(String query, {int page = 1}) async {
    final response = await _api.dio.get(
      '/series',
      queryParameters: {'search': query, 'page': page},
    );

    return ListPage(
      series: (response.data['data'] as List)
          .map((item) => Series.fromJson(item))
          .toList(),
      lastPage: response.data['last_page'] as int,
    );
  }
}