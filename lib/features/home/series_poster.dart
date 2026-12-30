import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import 'home_api.dart';

/// Dizi afişi, "Yeni eklendi" etiketi ve altında adı.
/// Ana sayfa ve Listem ekranı ortak kullanır.
class SeriesPoster extends StatelessWidget {
  const SeriesPoster({super.key, required this.series});

  final Series series;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 130,
              height: 195,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (series.posterUrl != null)
                    CachedNetworkImage(
                      imageUrl: series.posterUrl!,
                      fit: BoxFit.cover,
                    )
                  else
                    const ColoredBox(color: Colors.white12),
                  if (series.isNew) _newBadge(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            series.title ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _newBadge() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: ColoredBox(
        color: AppConfig.accentColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            Texts.get('series.new_badge'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppConfig.backgroundColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}