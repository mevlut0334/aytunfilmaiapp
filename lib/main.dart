import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/config.dart';
import 'core/storage.dart';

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
      home: const PingScreen(),
    );
  }
}

/// Geçici ekran: sunucu bağlantısını denemek için.
class PingScreen extends StatefulWidget {
  const PingScreen({super.key});

  @override
  State<PingScreen> createState() => _PingScreenState();
}

class _PingScreenState extends State<PingScreen> {
  final _api = Api(AppStorage());
  String _result = 'Bağlanıyor...';

  @override
  void initState() {
    super.initState();
    _ping();
  }

  Future<void> _ping() async {
    String result;

    try {
      final response = await _api.dio.get('/ping');
      result = 'Bağlandı\n${response.data}';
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