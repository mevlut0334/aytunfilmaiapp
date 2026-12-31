import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';

/// Abonelik tanıtımı. Satın alma, mağaza doğrulaması hazır olunca eklenecek.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(Texts.get('subscription.title')),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.workspace_premium,
                size: 72,
                color: AppConfig.accentColor,
              ),
              const SizedBox(height: 16),
              Text(
                Texts.get('subscription.info'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              Text(
                Texts.get('subscription.soon'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppConfig.accentColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}