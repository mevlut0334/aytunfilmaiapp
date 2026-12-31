import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../subscription/subscription_screen.dart';

/// Ana sayfada soldan açılan menü.
class AppMenu extends StatelessWidget {
  const AppMenu({super.key, required this.onLanguage});

  /// Dil ekranını açar.
  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppConfig.backgroundColor,
      child: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: Icon(
                Icons.workspace_premium,
                color: AppConfig.accentColor,
              ),
              title: Text(Texts.get('menu.subscription')),
              onTap: () => _openSubscription(context),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(Texts.get('menu.language')),
              onTap: () {
                // Önce menü kapanır, sonra dil ekranı açılır.
                Navigator.of(context).pop();
                onLanguage();
              },
            ),
            // Linki config.json'da boş olan satır görünmez.
            if (AppConfig.shareUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.share),
                title: Text(Texts.get('menu.share')),
                onTap: () => _share(context),
              ),
            if (AppConfig.contactUrl.isNotEmpty)
              _link(context, Icons.mail, 'menu.contact', AppConfig.contactUrl),
            if (AppConfig.privacyUrl.isNotEmpty)
              _link(
                context,
                Icons.privacy_tip,
                'menu.privacy',
                AppConfig.privacyUrl,
              ),
            if (AppConfig.termsUrl.isNotEmpty)
              _link(context, Icons.description, 'menu.terms', AppConfig.termsUrl),
          ],
        ),
      ),
    );
  }

  /// Telefonun tarayıcısında açılan menü satırı.
  Widget _link(BuildContext context, IconData icon, String key, String url) {
    return ListTile(
      leading: Icon(icon),
      title: Text(Texts.get(key)),
      onTap: () async {
        Navigator.of(context).pop();

        final uri = Uri.tryParse(url);

        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }

  /// Telefonun paylaşım penceresini açar.
  Future<void> _share(BuildContext context) async {
    // iPad, pencerenin nereden açılacağını ister.
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;

    Navigator.of(context).pop();

    await SharePlus.instance.share(
      ShareParams(
        text: '${AppConfig.appName}\n${AppConfig.shareUrl}',
        sharePositionOrigin: origin,
      ),
    );
  }

  void _openSubscription(BuildContext context) {
    final navigator = Navigator.of(context);

    // Geri dönünce menü açık kalmasın.
    navigator.pop();
    navigator.push(
      MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
    );
  }
}