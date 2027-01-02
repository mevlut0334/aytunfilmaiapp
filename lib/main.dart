import 'dart:io';

import 'package:dio/dio.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/config.dart';
import 'core/storage.dart';
import 'core/texts.dart';
import 'features/account/account_api.dart';
import 'features/account/account_screen.dart';
import 'features/category/category_api.dart';
import 'features/home/home_api.dart';
import 'features/home/home_screen.dart';
import 'features/language/language_api.dart';
import 'features/language/language_screen.dart';
import 'features/list/list_api.dart';
import 'features/points/points_api.dart';
import 'features/search/search_api.dart';
import 'features/series/series_api.dart';
import 'features/subscription/purchase_service.dart';
import 'features/subscription/subscription_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Reklam sistemi arka planda hazırlanır, açılışı bekletmez.
  MobileAds.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppConfig.backgroundColor,
      ),
      home: const StartScreen(),
    );
  }
}

/// Açılış: giriş yapar, metinleri alır, sonra ana sayfayı gösterir.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _storage = AppStorage();
  late final _api = Api(_storage);
  late final _account = AccountApi(_api, _storage);
  late final _purchases = PurchaseService(_api);
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _purchases.start();
    _start();
  }

  @override
  void dispose() {
    _purchases.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final viewer = await _account.signIn();

      // Kayıtlı dil tercihi cihaz dilinden önce gelir.
      _api.language = viewer.language ?? _api.language;
      await Texts.load(_api);

      // Doğrulaması yarım kalan abonelik varsa tamamlanır; açılışı bekletmez.
      if (!viewer.isGuest && Platform.isAndroid) {
        _purchases.restore();
      }

      _ready = true;
    } on DioException catch (e) {
      _error = '${e.response?.data ?? e.message}';
    }

    if (mounted) {
      setState(() {});
    }
  }

  /// Oturum değiştiyse ana sayfa yeni oturumla baştan yüklenir.
  Future<void> _openAccount() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AccountScreen(api: _account)),
    );

    if (changed == true) {
      await _reload();
    }
  }

  void _openSubscription() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionScreen(
          purchases: _purchases,
          account: _account,
          pointsApi: PointsApi(_api),
        ),
      ),
    );
  }

  /// Dil değiştiyse metinler ve ana sayfa yeni dilde yüklenir.
  Future<void> _openLanguage() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LanguageScreen(api: LanguageApi(_api)),
      ),
    );

    if (changed == true) {
      await _reload();
    }
  }

  Future<void> _reload() async {
    if (!mounted) return;

    setState(() => _ready = false);
    await _start();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return HomeScreen(
        api: HomeApi(_api),
        seriesApi: SeriesApi(_api),
        pointsApi: PointsApi(_api),
        listApi: ListApi(_api),
        categoryApi: CategoryApi(_api),
        searchApi: SearchApi(_api),
        onAccount: _openAccount,
        onSubscription: _openSubscription,
        onLanguage: _openLanguage,
      );
    }

    return Scaffold(
      body: Center(
        child: _error == null
            ? CircularProgressIndicator(color: AppConfig.accentColor)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
      ),
    );
  }
}