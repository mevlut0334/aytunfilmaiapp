import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/config.dart';
import 'core/storage.dart';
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

/// Geçici ekran: misafir girişini denemek için.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _storage = AppStorage();
  late final _account = AccountApi(Api(_storage), _storage);
  String _result = 'Giriş yapılıyor...';

  @override
  void initState() {
    super.initState();
    _signIn();
  }

  Future<void> _signIn() async {
    String result;

    try {
      final viewer = await _account.signIn();
      result = viewer.isGuest
          ? 'Misafir olarak giriş yapıldı'
          : 'Giriş yapıldı\n${viewer.email}';
    } on DioException catch (e) {
      result = 'Hata\n${e.response?.data ?? e.message}';
    }

    if (mounted) {
      setState(() => _result = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _result,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppConfig.accentColor, fontSize: 18),
          ),
        ),
      ),
    );
  }
}