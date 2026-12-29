import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import 'home_api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});

  final HomeApi api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<HomeSection>> _sections = widget.api.sections();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(
          AppConfig.appName,
          style: TextStyle(color: AppConfig.accentColor),
        ),
      ),
      body: FutureBuilder<List<HomeSection>>(
        future: _sections,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppConfig.accentColor),
            );
          }

          return ListView(
            children: snapshot.data!.map(_section).toList(),
          );
        },
      ),
    );
  }

  /// Satır başlığı ve yana kaydırılan afişler.
  Widget _section(HomeSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            section.title ?? '',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 225,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: section.series.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, index) => _poster(section.series[index]),
          ),
        ),
      ],
    );
  }

  Widget _poster(Series series) {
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