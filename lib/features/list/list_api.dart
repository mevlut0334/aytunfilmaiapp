import '../../core/api.dart';
import '../home/home_api.dart';

/// Listem'in tek sayfası.
class ListPage {
  const ListPage({required this.series, required this.lastPage});

  final List<Series> series;
  final int lastPage;
}

class ListApi {
  ListApi(this._api);

  final Api _api;

  /// İzleyicinin listesi; en son eklenen en üstte.
  Future<ListPage> fetch({int page = 1}) async {
    final response = await _api.dio.get(
      '/list',
      queryParameters: {'page': page},
    );

    return ListPage(
      series: (response.data['data'] as List)
          .map((item) => Series.fromJson(item))
          .toList(),
      lastPage: response.data['last_page'] as int,
    );
  }

  /// Dizi listede mi?
  Future<bool> contains(int seriesId) async {
    final response = await _api.dio.get('/list/$seriesId');

    return response.data['data']['in_list'] as bool;
  }

  Future<void> add(int seriesId) async {
    await _api.dio.post('/list/$seriesId');
  }

  Future<void> remove(int seriesId) async {
    await _api.dio.delete('/list/$seriesId');
  }
}