import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/config.dart';
import 'core/storage.dart';
import 'core/texts.dart';
import 'features/account/account_api.dart';

void main() {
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

/// Geçici ekran: giriş ve metinleri denemek için.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _storage = AppStorage();
  late final _api = Api(_storage);
  late final _account = AccountApi(_api, _storage);
  String? _result;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    String result;

    try {
      final viewer = await _account.signIn();

      // Kayıtlı dil tercihi cihaz dilinden önce gelir.
      _api.language = viewer.language ?? _api.language;
      await Texts.load(_api);

      result = viewer.isGuest
          ? Texts.get('guest.signed_in')
          : '${viewer.email}';
    } on DioException catch (e) {
      result = '${e.response?.data ?? e.message}';
    }

    if (mounted) {
      setState(() => _result = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _result == null
            ? CircularProgressIndicator(color: AppConfig.accentColor)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _result!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppConfig.accentColor,
                    fontSize: 18,
                  ),
                ),
              ),
      ),
    );
  }
}