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

class SeriesApi {
  SeriesApi(this._api);

  final Api _api;

  Future<SeriesDetail> detail(int id) async {
    final response = await _api.dio.get('/series/$id');

    return SeriesDetail.fromJson(response.data['data']);
  }

  /// Bölümü açar (puan burada düşer) ve video linkini döndürür.
  Future<String> open(int episodeId) async {
    final response = await _api.dio.post('/episodes/$episodeId/open');
    final videos = response.data['data']['videos'] as List;

    // Önce uygulamanın dili, yoksa Türkçe, o da yoksa ilk video.
    final language = _api.language.split('-').first;

    Map<String, dynamic>? find(String code) {
      for (final video in videos) {
        if (video['language'] == code) {
          return video;
        }
      }

      return null;
    }

    final video = find(language) ?? find('tr') ?? videos.first;

    return video['video_url'] as String;
  }
}