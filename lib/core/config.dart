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

  static final backgroundColor = _color(
    const String.fromEnvironment('COLOR_BACKGROUND'),
  );
  static final accentColor = _color(
    const String.fromEnvironment('COLOR_ACCENT'),
  );

  static Color _color(String hex) => Color(int.parse('FF$hex', radix: 16));
}