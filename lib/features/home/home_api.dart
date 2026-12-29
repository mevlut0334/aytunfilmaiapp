import '../../core/api.dart';

class Series {
  const Series({
    required this.id,
    required this.isNew,
    this.title,
    this.posterUrl,
    this.coverUrl,
  });

  factory Series.fromJson(Map<String, dynamic> json) => Series(
        id: json['id'] as int,
        isNew: json['is_new'] as bool,
        title: json['title'] as String?,
        posterUrl: json['poster_url'] as String?,
        coverUrl: json['cover_url'] as String?,
      );

  final int id;
  final bool isNew;
  final String? title;
  final String? posterUrl;
  final String? coverUrl;
}

/// Ana sayfadaki bir satır.
class HomeSection {
  const HomeSection({required this.series, this.title});

  factory HomeSection.fromJson(Map<String, dynamic> json) => HomeSection(
        title: json['title'] as String?,
        series: (json['series'] as List)
            .map((item) => Series.fromJson(item))
            .toList(),
      );

  final String? title;
  final List<Series> series;
}

/// Ana sayfanın üstündeki reklam görseli.
class Slide {
  const Slide({required this.imageUrl, required this.linkUrl});

  factory Slide.fromJson(Map<String, dynamic> json) => Slide(
        imageUrl: json['image_url'] as String,
        linkUrl: json['link_url'] as String,
      );

  final String imageUrl;
  final String linkUrl;
}

class HomeApi {
  HomeApi(this._api);

  final Api _api;

  Future<List<Slide>> slides() async {
    final response = await _api.dio.get('/slides');

    return (response.data['data'] as List)
        .map((item) => Slide.fromJson(item))
        .toList();
  }

  Future<List<HomeSection>> sections() async {
    final response = await _api.dio.get('/home');

    return (response.data['data'] as List)
        .map((item) => HomeSection.fromJson(item))
        .toList();
  }
}