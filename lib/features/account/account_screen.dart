import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import 'account_api.dart';

/// Misafire giriş / kayıt formu, hesabı olana çıkış ve hesap silme.
/// Oturum değişirse ekran true döndürerek kapanır.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.api});

  final AccountApi api;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordRepeat = TextEditingController();

  /// "Kayıt ol" düğmesine basılınca şifre tekrar alanı açılır.
  bool _registering = false;

  Viewer? _viewer;

  /// İstek sürerken düğmeler kapalıdır.
  bool _busy = false;

  /// Gösterilecek uyarının metin anahtarı.
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordRepeat.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final viewer = await widget.api.signIn();

      if (mounted) {
        setState(() => _viewer = viewer);
      }
    } on DioException {
      if (mounted) {
        setState(() => _error = 'account.failed');
      }
    }
  }

  Future<void> _run(Future<Viewer> Function() request) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await request();

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      final code = data is Map ? data['code'] : null;

      final key = switch (code) {
        'email_taken' => 'account.email_taken',
        'invalid_credentials' => 'account.invalid_credentials',
        _ => e.response?.statusCode == 422
            ? 'account.invalid_input'
            : 'account.failed',
      };

      if (mounted) {
        setState(() {
          _busy = false;
          _error = key;
        });
      }
    }
  }

  void _submit({required bool isRegister}) {
    // İlk basışta yalnızca tekrar alanı açılır, giriş düğmesi alanı kapatır.
    if (isRegister != _registering) {
      setState(() {
        _registering = isRegister;
        _error = null;
        _passwordRepeat.clear();
      });

      if (isRegister) {
        return;
      }
    }

    final email = _email.text.trim();
    final password = _password.text;
    final minLength = isRegister ? 8 : 1;

    if (!email.contains('@') || password.length < minLength) {
      setState(() => _error = 'account.invalid_input');
      return;
    }

    if (isRegister && password != _passwordRepeat.text) {
      setState(() => _error = 'account.password_mismatch');
      return;
    }

    _run(
      () => isRegister
          ? widget.api.register(email, password)
          : widget.api.login(email, password),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppConfig.backgroundColor,
        content: Text(Texts.get('account.delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              Texts.get('account.cancel'),
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              Texts.get('account.delete'),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _run(widget.api.deleteAccount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewer = _viewer;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(Texts.get('account.title')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (viewer == null && _error == null)
            Center(
              child: CircularProgressIndicator(color: AppConfig.accentColor),
            ),
          if (viewer != null)
            ...viewer.isGuest ? _guestForm() : _accountInfo(viewer),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              Texts.get(_error!),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _guestForm() {
    return [
      TextField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        decoration: InputDecoration(labelText: Texts.get('account.email')),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _password,
        obscureText: true,
        maxLength: 72,
        decoration: InputDecoration(
          labelText: Texts.get('account.password'),
          counterText: '',
        ),
      ),
      if (_registering) ...[
        const SizedBox(height: 16),
        TextField(
          controller: _passwordRepeat,
          obscureText: true,
          maxLength: 72,
          decoration: InputDecoration(
            labelText: Texts.get('account.password_repeat'),
            counterText: '',
          ),
        ),
      ],
      const SizedBox(height: 24),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppConfig.accentColor,
          foregroundColor: AppConfig.backgroundColor,
        ),
        onPressed: _busy ? null : () => _submit(isRegister: false),
        child: Text(Texts.get('account.login')),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConfig.accentColor,
        ),
        onPressed: _busy ? null : () => _submit(isRegister: true),
        child: Text(Texts.get('account.register')),
      ),
    ];
  }

  List<Widget> _accountInfo(Viewer viewer) {
    return [
      Text(
        viewer.email ?? '',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18),
      ),
      const SizedBox(height: 24),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppConfig.accentColor,
          foregroundColor: AppConfig.backgroundColor,
        ),
        onPressed: _busy ? null : () => _run(widget.api.logout),
        child: Text(Texts.get('account.logout')),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _busy ? null : _confirmDelete,
        child: Text(
          Texts.get('account.delete'),
          style: const TextStyle(color: Colors.redAccent),
        ),
      ),
    ];
  }
}