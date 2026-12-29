import '../../core/api.dart';

class Episode {
  const Episode({
    required this.id,
    required this.number,
    required this.isPremium,
    this.title,
    this.description,
    this.coverUrl,
    this.durationSeconds,
  });

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
        id: json['id'] as int,
        number: json['number'] as int,
        isPremium: json['is_premium'] as bool,
        title: json['title'] as String?,
        description: json['description'] as String?,
        coverUrl: json['cover_url'] as String?,
        durationSeconds: json['duration_seconds'] as int?,
      );

  final int id;
  final int number;
  final bool isPremium;
  final String? title;
  final String? description;
  final String? coverUrl;
  final int? durationSeconds;
}

class Season {
  const Season({required this.number, required this.episodes, this.title});

  factory Season.fromJson(Map<String, dynamic> json) => Season(
        number: json['number'] as int,
        title: json['title'] as String?,
        episodes: (json['episodes'] as List)
            .map((item) => Episode.fromJson(item))
            .toList(),
      );

  final int number;
  final String? title;
  final List<Episode> episodes;
}

/// Dizi detay ekranının verisi. Video linki burada gelmez.
class SeriesDetail {
  const SeriesDetail({
    required this.seasons,
    this.title,
    this.description,
    this.coverUrl,
  });

  factory SeriesDetail.fromJson(Map<String, dynamic> json) => SeriesDetail(
        title: json['title'] as String?,
        description: json['description'] as String?,
        coverUrl: json['cover_url'] as String?,
        seasons: (json['seasons'] as List)
            .map((item) => Season.fromJson(item))
            .toList(),
      );

  final String? title;
  final String? description;
  final String? coverUrl;
  final List<Season> seasons;
}

/// Bir bölümün tek dildeki videosu.
class Video {
  const Video({required this.language, required this.url});

  factory Video.fromJson(Map<String, dynamic> json) => Video(
        language: json['language'] as String,
        url: json['video_url'] as String,
      );

  final String language;
  final String url;
}

class SeriesApi {
  SeriesApi(this._api);

  final Api _api;

  /// Panelde seçili varsayılan dil; bir kez sorulur.
  String? _defaultLanguage;

  Future<SeriesDetail> detail(int id) async {
    final response = await _api.dio.get('/series/$id');

    return SeriesDetail.fromJson(response.data['data']);
  }

  /// Bölümü açar (puan burada düşer) ve bütün dillerdeki videoları döndürür.
  /// İlk sıradaki video oynatılacak olandır.
  Future<List<Video>> open(int episodeId) async {
    // Puan düşmeden önce sorulur; hata olursa izleyici puan kaybetmez.
    final fallback = _defaultLanguage ??= await _fetchDefaultLanguage();

    final response = await _api.dio.post('/episodes/$episodeId/open');
    final videos = (response.data['data']['videos'] as List)
        .map((item) => Video.fromJson(item))
        .toList();

    // Önce uygulamanın dili, yoksa varsayılan dil, o da yoksa ilk video.
    final language = _api.language.split('-').first;
    var index = videos.indexWhere((video) => video.language == language);

    if (index < 0) {
      index = videos.indexWhere((video) => video.language == fallback);
    }

    if (index > 0) {
      videos.insert(0, videos.removeAt(index));
    }

    return videos;
  }

  Future<String> _fetchDefaultLanguage() async {
    final response = await _api.dio.get('/languages');
    final languages = response.data['data'] as List;

    return languages.firstWhere((item) => item['is_default'] == true)['code']
        as String;
  }
}