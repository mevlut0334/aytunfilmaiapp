import '../../core/api.dart';
import '../home/home_api.dart';
import '../list/list_api.dart';

/// Ana sayfadaki bir kategori düğmesi.
class Category {
  const Category({required this.id, this.name});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as int,
        name: json['name'] as String?,
      );

  final int id;
  final String? name;
}

class CategoryApi {
  CategoryApi(this._api);

  final Api _api;

  /// Yalnızca yayında dizisi olan kategoriler, ada göre sıralı.
  Future<List<Category>> categories() async {
    final response = await _api.dio.get('/categories');

    return (response.data['data'] as List)
        .map((item) => Category.fromJson(item))
        .toList();
  }

  /// Kategorinin dizileri; en son eklenen en üstte.
  /// Sayfa yapısı Listem ile aynı olduğu için ListPage kullanılır.
  Future<ListPage> series(int categoryId, {int page = 1}) async {
    final response = await _api.dio.get(
      '/series',
      queryParameters: {'category': categoryId, 'page': page},
    );

    return ListPage(
      series: (response.data['data'] as List)
          .map((item) => Series.fromJson(item))
          .toList(),
      lastPage: response.data['last_page'] as int,
    );
  }
}