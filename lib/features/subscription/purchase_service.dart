import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/api.dart';
import '../../core/config.dart';

/// Mağazadan satın alma ve sunucuda doğrulatma. Şimdilik yalnızca Android.
class PurchaseService extends ChangeNotifier {
  PurchaseService(this._api);

  final Api _api;
  StreamSubscription<List<PurchaseDetails>>? _updates;
  bool _restoring = false;

  /// Fiyat mağazadan okunur; bulunamazsa null.
  ProductDetails? product;

  bool busy = false;

  /// Ekranda gösterilecek metnin anahtarı.
  String? messageKey;

  /// Yarım kalan satın almalar da gelsin diye uygulama açılırken çağrılır.
  void start() {
    if (!Platform.isAndroid) return;

    _updates ??= InAppPurchase.instance.purchaseStream.listen(_onPurchases);
  }

  Future<void> loadProduct() async {
    const id = AppConfig.subscriptionProductIdAndroid;

    messageKey = null;

    if (!Platform.isAndroid || id.isEmpty) return;
    if (!await InAppPurchase.instance.isAvailable()) return;

    final response = await InAppPurchase.instance.queryProductDetails({id});

    if (response.productDetails.isNotEmpty) {
      product = response.productDetails.first;
      notifyListeners();
    }
  }

  Future<void> buy() async {
    final details = product;

    if (details == null || busy) return;

    _set(busy: true);

    try {
      final started = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
      );

      if (!started) _set(messageKey: 'subscription.failed');
    } catch (_) {
      _set(messageKey: 'subscription.failed');
    }
  }

  Future<void> restore() async {
    if (busy) return;

    _restoring = true;
    _set(busy: true);

    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {
      _restoring = false;
      _set(messageKey: 'subscription.failed');
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    final restoring = _restoring;
    _restoring = false;

    if (purchases.isEmpty) {
      _set(messageKey: restoring ? 'subscription.nothing' : null);

      return;
    }

    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.canceled:
          _set();
        case PurchaseStatus.error:
          _set(messageKey: 'subscription.failed');
        case PurchaseStatus.pending:
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verify(purchase);
      }
    }
  }

  Future<void> _verify(PurchaseDetails purchase) async {
    final pending = purchase.status == PurchaseStatus.pending;

    _set(busy: true);

    try {
      final response = await _api.dio.post(
        '/subscription',
        data: {
          'purchase_token': purchase.verificationData.serverVerificationData,
        },
      );
      final active = response.data['data']['is_subscriber'] as bool;

      // Sunucu doğrulamadan satın alma tamamlanmış sayılmaz.
      if (!pending && purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }

      _set(
        messageKey: pending
            ? 'subscription.pending'
            : active
                ? 'subscription.active'
                : 'subscription.nothing',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final code = data is Map ? data['code'] : null;

      _set(
        messageKey: switch (code) {
          'account_required' => 'subscription.login',
          'subscription_in_use' => 'subscription.in_use',
          _ => 'subscription.failed',
        },
      );
    } catch (_) {
      _set(messageKey: 'subscription.failed');
    }
  }

  void _set({bool busy = false, String? messageKey}) {
    this.busy = busy;
    this.messageKey = messageKey;
    notifyListeners();
  }

  @override
  void dispose() {
    _updates?.cancel();
    super.dispose();
  }
}