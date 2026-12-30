import 'dart:io';

import '../../core/api.dart';

/// İzleyicinin puan durumu ve ödüllü reklam bilgileri.
class Points {
  const Points({
    required this.balance,
    required this.isSubscriber,
    required this.episodePrice,
    required this.adRewardPoints,
    required this.adsRemainingToday,
    required this.nextAdInSeconds,
    required this.ssvUserId,
    this.rewardedUnitId,
  });

  factory Points.fromJson(Map<String, dynamic> json) {
    final unitId =
        json['rewarded_unit_ids'][Platform.isIOS ? 'ios' : 'android']
            as String?;

    return Points(
      balance: json['balance'] as int,
      isSubscriber: json['is_subscriber'] as bool,
      episodePrice: json['episode_price'] as int,
      adRewardPoints: json['ad_reward_points'] as int,
      adsRemainingToday: json['ads_remaining_today'] as int,
      nextAdInSeconds: json['next_ad_in_seconds'] as int,
      ssvUserId: json['ssv_user_id'] as String,
      rewardedUnitId: unitId == null || unitId.isEmpty ? null : unitId,
    );
  }

  final int balance;
  final bool isSubscriber;
  final int episodePrice;
  final int adRewardPoints;
  final int adsRemainingToday;
  final int nextAdInSeconds;

  /// Reklamla birlikte AdMob'a gider; Google puanı bu izleyiciye yazdırır.
  final String ssvUserId;

  /// Bu platform için reklam kimliği girilmemişse null.
  final String? rewardedUnitId;

  /// Abonede ve reklam kimliği yoksa "Reklam izle" butonu gizlenir.
  bool get canShowAdButton => !isSubscriber && rewardedUnitId != null;
}

class PointsApi {
  PointsApi(this._api);

  final Api _api;

  Future<Points> fetch() async {
    final response = await _api.dio.get('/viewer/points');

    return Points.fromJson(response.data['data']);
  }
}