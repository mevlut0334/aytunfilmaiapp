import 'dart:io';
import 'dart:ui';

/// Uygulamaya özel değerler apps/SLUG/config.json dosyasından gelir..
/// Çalıştırırken: --dart-define-from-file=apps/kinora/config.json
class AppConfig {
  static const appSlug = String.fromEnvironment('APP_SLUG');
  static const appName = String.fromEnvironment('APP_NAME');
  static const apiUrl = String.fromEnvironment('API_URL');

  static const subscriptionProductIdAndroid =
      String.fromEnvironment('SUBSCRIPTION_PRODUCT_ID_ANDROID');
  static const subscriptionProductIdIos =
      String.fromEnvironment('SUBSCRIPTION_PRODUCT_ID_IOS');

  static const contactUrl = String.fromEnvironment('CONTACT_URL');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL');
  static const termsUrl = String.fromEnvironment('TERMS_URL');

  static const _shareUrlAndroid = String.fromEnvironment('SHARE_URL_ANDROID');
  static const _shareUrlIos = String.fromEnvironment('SHARE_URL_IOS');

  /// Paylaşılan mağaza linki, telefonun sistemine göre.
  static String get shareUrl =>
      Platform.isIOS ? _shareUrlIos : _shareUrlAndroid;

  static final backgroundColor = _color(
    const String.fromEnvironment('COLOR_BACKGROUND'),
  );
  static final accentColor = _color(
    const String.fromEnvironment('COLOR_ACCENT'),
  );

  static Color _color(String hex) => Color(int.parse('FF$hex', radix: 16));
}