import 'dart:async';

import 'package:dio/dio.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import 'points_api.dart';

/// Puan yetmeyince açılan pencere: bakiye, bölüm bedeli ve ödüllü reklam.
class AdDialog extends StatefulWidget {
  const AdDialog({super.key, required this.api, required this.points});

  final PointsApi api;
  final Points points;

  @override
  State<AdDialog> createState() => _AdDialogState();
}

class _AdDialogState extends State<AdDialog> {
  late Points _points = widget.points;

  /// Sonraki reklama kalan saniye.
  late int _wait = widget.points.nextAdInSeconds;

  /// Reklam yüklenirken, oynarken ve puan beklenirken buton kapalıdır.
  bool _busy = false;

  /// Pencerede gösterilecek bilginin metin anahtarı.
  String? _message;

  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_wait > 0) {
        setState(() => _wait--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _watchAd() {
    setState(() {
      _busy = true;
      _message = null;
    });

    RewardedAd.load(
      adUnitId: _points.rewardedUnitId!,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: _show,
        onAdFailedToLoad: (_) => _fail(),
      ),
    );
  }

  Future<void> _show(RewardedAd ad) async {
    // Pencere yüklenme sırasında kapatıldıysa reklam gösterilmez.
    if (!mounted) {
      ad.dispose();
      return;
    }

    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _afterAd(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _fail();
      },
    );

    await ad.setServerSideOptions(
      ServerSideVerificationOptions(userId: _points.ssvUserId),
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
  }

  void _fail() {
    if (!mounted) {
      return;
    }

    setState(() {
      _busy = false;
      _message = 'points.ad_failed';
    });
  }

  /// Puanı sunucuya Google bildirir; bakiye artana kadar birkaç kez sorulur.
  Future<void> _afterAd(bool earned) async {
    if (!mounted) {
      return;
    }

    if (!earned) {
      setState(() => _busy = false);
      return;
    }

    final before = _points.balance;

    setState(() => _message = 'points.checking');

    for (var i = 0; i < 5 && _points.balance <= before; i++) {
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) {
        return;
      }

      try {
        final points = await widget.api.fetch();

        if (!mounted) {
          return;
        }

        setState(() {
          _points = points;
          _wait = points.nextAdInSeconds;
        });
      } on DioException {
        // Bağlantı hatasında sıradaki denemeye geçilir.
      }
    }

    setState(() {
      _busy = false;
      _message = _points.balance > before ? null : 'points.pending';
    });
  }

  @override
  Widget build(BuildContext context) {
    final limitReached = _points.adsRemainingToday <= 0;

    return AlertDialog(
      backgroundColor: AppConfig.backgroundColor,
      title: Text(Texts.get('points.title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${Texts.get('points.balance')}: ${_points.balance}'),
          const SizedBox(height: 4),
          Text('${Texts.get('points.price')}: ${_points.episodePrice}'),
          if (_points.canShowAdButton && limitReached) ...[
            const SizedBox(height: 12),
            Text(Texts.get('points.daily_limit')),
          ],
          if (_points.canShowAdButton && !limitReached && _wait > 0) ...[
            const SizedBox(height: 12),
            Text('${Texts.get('points.wait')}: $_wait'),
          ],
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(Texts.get(_message!)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            Texts.get('points.close'),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        if (_points.canShowAdButton)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppConfig.accentColor,
              foregroundColor: AppConfig.backgroundColor,
            ),
            onPressed: _busy || limitReached || _wait > 0 ? null : _watchAd,
            child: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    '${Texts.get('points.watch_ad')} (+${_points.adRewardPoints})',
                  ),
          ),
      ],
    );
  }
}