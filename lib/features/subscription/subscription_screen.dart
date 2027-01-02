import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../account/account_api.dart';
import '../points/points_api.dart';
import 'purchase_service.dart';

/// Aylık abonelik: fiyat, satın alma ve geri yükleme.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({
    super.key,
    required this.purchases,
    required this.account,
    required this.pointsApi,
  });

  final PurchaseService purchases;
  final AccountApi account;
  final PointsApi pointsApi;

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _subscriber = false;
  bool _loginNeeded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await widget.purchases.loadProduct();

      final points = await widget.pointsApi.fetch();

      if (mounted) {
        setState(() => _subscriber = points.isSubscriber);
      }
    } catch (_) {
      // Fiyat ya da durum alınamazsa ekran bilgi metniyle kalır.
    }
  }

  /// Abonelik hesaba bağlıdır; misafire ödeme ekranı açılmaz.
  Future<void> _ifSignedIn(Future<void> Function() action) async {
    try {
      final viewer = await widget.account.signIn();

      if (!mounted) return;

      setState(() => _loginNeeded = viewer.isGuest);

      if (!viewer.isGuest) await action();
    } catch (_) {
      // Bağlantı yoksa işlem başlatılmaz.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(Texts.get('subscription.title')),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: widget.purchases,
            builder: (context, _) => _content(),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final purchases = widget.purchases;
    final product = purchases.product;
    final active =
        _subscriber || purchases.messageKey == 'subscription.active';
    final messageKey = active
        ? 'subscription.active'
        : _loginNeeded
            ? 'subscription.login'
            : purchases.messageKey;

    return Column(
      children: [
        Icon(
          Icons.workspace_premium,
          size: 72,
          color: AppConfig.accentColor,
        ),
        const SizedBox(height: 16),
        Text(
          Texts.get('subscription.info'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 24),
        if (purchases.busy)
          CircularProgressIndicator(color: AppConfig.accentColor)
        else if (!active) ...[
          if (product == null)
            Text(
              Texts.get('subscription.unavailable'),
              textAlign: TextAlign.center,
            )
          else
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppConfig.accentColor,
                foregroundColor: AppConfig.backgroundColor,
              ),
              onPressed: () => _ifSignedIn(purchases.buy),
              child: Text(
                '${Texts.get('subscription.buy')} · ${product.price}'
                ' / ${Texts.get('subscription.month')}',
              ),
            ),
          TextButton(
            onPressed: () => _ifSignedIn(purchases.restore),
            child: Text(Texts.get('subscription.restore')),
          ),
        ],
        if (messageKey != null) ...[
          const SizedBox(height: 16),
          Text(
            Texts.get(messageKey),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppConfig.accentColor),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          Texts.get('subscription.renews'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}