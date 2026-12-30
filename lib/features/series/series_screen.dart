import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../list/list_api.dart';
import '../points/ad_dialog.dart';
import '../points/points_api.dart';
import 'player_screen.dart';
import 'series_api.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({
    super.key,
    required this.api,
    required this.pointsApi,
    required this.listApi,
    required this.seriesId,
  });

  final SeriesApi api;
  final PointsApi pointsApi;
  final ListApi listApi;
  final int seriesId;

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  late final Future<SeriesDetail> _series = widget.api.detail(widget.seriesId);

  /// Seçili sezonun listedeki sırası.
  int _selected = 0;

  /// Bölüm açılırken ikinci dokunuş ikinci kez puan düşürmesin.
  bool _opening = false;

  /// Dizi listede mi? Cevap gelene kadar null, düğme görünmez.
  bool? _inList;

  /// İstek sürerken düğmeye tekrar basılamasın.
  bool _savingList = false;

  @override
  void initState() {
    super.initState();
    _loadInList();
  }

  Future<void> _loadInList() async {
    try {
      final inList = await widget.listApi.contains(widget.seriesId);

      if (mounted) {
        setState(() => _inList = inList);
      }
    } on DioException {
      // Sorulamazsa düğme gizli kalır, dizi yine izlenebilir.
    }
  }

  Future<void> _toggleList() async {
    final inList = _inList!;

    setState(() => _savingList = true);

    try {
      if (inList) {
        await widget.listApi.remove(widget.seriesId);
      } else {
        await widget.listApi.add(widget.seriesId);
      }

      _inList = !inList;
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Texts.get('list.failed'))),
        );
      }
    }

    if (mounted) {
      setState(() => _savingList = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppConfig.backgroundColor),
      body: FutureBuilder<SeriesDetail>(
        future: _series,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppConfig.accentColor),
            );
          }

          return _content(snapshot.data!);
        },
      ),
    );
  }

  Future<void> _play(Episode episode) async {
    if (_opening) {
      return;
    }

    _opening = true;

    try {
      final videos = await widget.api.open(episode.id);

      if (mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PlayerScreen(videos: videos)),
        );
      }
    } on DioException catch (e) {
      final status = e.response?.statusCode;

      // Puan yetmiyorsa reklam penceresi açılır.
      if (status == 402 && await _showAdDialog()) {
        return;
      }

      final key = switch (status) {
        402 => 'episode.insufficient_points',
        403 => 'episode.premium_required',
        _ => 'episode.open_failed',
      };

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Texts.get(key))),
        );
      }
    } finally {
      _opening = false;
    }
  }

  /// Puan bilgisi alınamazsa false döner, yerine alt uyarı gösterilir.
  Future<bool> _showAdDialog() async {
    try {
      final points = await widget.pointsApi.fetch();

      if (mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AdDialog(api: widget.pointsApi, points: points),
        );
      }

      return true;
    } on DioException {
      return false;
    }
  }

  Widget _content(SeriesDetail series) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _cover(series.coverUrl),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                series.title ?? '',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                series.description ?? '',
                style: const TextStyle(color: Colors.white70),
              ),
              if (_inList != null) ...[
                const SizedBox(height: 12),
                _listButton(),
              ],
            ],
          ),
        ),
        if (series.seasons.isNotEmpty) ...[
          _seasonTabs(series.seasons),
          const SizedBox(height: 8),
          ...series.seasons[_selected].episodes.map(_episode),
        ],
      ],
    );
  }

  Widget _listButton() {
    final inList = _inList!;

    return OutlinedButton.icon(
      onPressed: _savingList ? null : _toggleList,
      style: OutlinedButton.styleFrom(foregroundColor: AppConfig.accentColor),
      icon: Icon(inList ? Icons.check : Icons.add),
      label: Text(Texts.get(inList ? 'list.added' : 'list.add')),
    );
  }

  /// Yatay (16:9) görsel.
  Widget _cover(String? url) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: url == null
          ? const ColoredBox(color: Colors.white12)
          : CachedNetworkImage(imageUrl: url, fit: BoxFit.cover),
    );
  }

  /// Yan yana sezon düğmeleri; sığmazsa yana kaydırılır.
  Widget _seasonTabs(List<Season> seasons) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < seasons.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(seasons[i].title ?? '${seasons[i].number}'),
                selected: i == _selected,
                showCheckmark: false,
                selectedColor: AppConfig.accentColor,
                labelStyle: TextStyle(
                  color: i == _selected
                      ? AppConfig.backgroundColor
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) => setState(() => _selected = i),
              ),
            ),
        ],
      ),
    );
  }

  Widget _episode(Episode episode) {
    final duration = _duration(episode.durationSeconds);

    return ListTile(
      onTap: () => _play(episode),
      leading: SizedBox(width: 96, child: _cover(episode.coverUrl)),
      title: Text(episode.title ?? '${episode.number}'),
      subtitle: duration == null ? null : Text(duration),
      trailing: episode.isPremium
          ? Icon(Icons.lock, color: AppConfig.accentColor)
          : null,
    );
  }

  /// Saniyeyi dakika:saniye biçimine çevirir.
  String? _duration(int? seconds) {
    if (seconds == null) {
      return null;
    }

    final rest = '${seconds % 60}'.padLeft(2, '0');

    return '${seconds ~/ 60}:$rest';
  }
}