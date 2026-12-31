import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import 'language_api.dart';

/// Dil seçme ekranı. Dil değiştiyse geriye true döner.
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key, required this.api});

  final LanguageApi api;

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late final Future<List<Language>> _languages = widget.api.languages();

  /// Kayıt sürerken ikinci dokunuş yok sayılır.
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(Texts.get('language.title')),
      ),
      body: FutureBuilder<List<Language>>(
        future: _languages,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(Texts.get('language.failed')));
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppConfig.accentColor),
            );
          }

          final languages = snapshot.data!;
          final selected = _selectedCode(languages);

          return ListView(
            children: [
              for (final language in languages)
                ListTile(
                  title: Text(language.name),
                  trailing: language.code == selected
                      ? Icon(Icons.check, color: AppConfig.accentColor)
                      : null,
                  onTap: () => _select(language.code, selected),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Önce tam eşleşme, yoksa ana dil eşleşmesi (tr-TR için tr).
  String? _selectedCode(List<Language> languages) {
    final current = widget.api.current.toLowerCase();

    for (final code in [current, current.split('-').first]) {
      for (final language in languages) {
        if (language.code.toLowerCase() == code) return language.code;
      }
    }

    return null;
  }

  Future<void> _select(String code, String? selected) async {
    if (_saving) return;

    if (code == selected) {
      Navigator.of(context).pop(false);
      return;
    }

    _saving = true;

    try {
      await widget.api.select(code);

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on DioException {
      _saving = false;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Texts.get('language.failed'))),
        );
      }
    }
  }
}