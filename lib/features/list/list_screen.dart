import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../home/home_api.dart';
import '../home/series_poster.dart';
import '../points/points_api.dart';
import '../series/series_api.dart';
import '../series/series_screen.dart';
import 'list_api.dart';

/// İzleyicinin listesine eklediği diziler.
class ListScreen extends StatefulWidget {
  const ListScreen({
    super.key,
    required this.api,
    required this.seriesApi,
    required this.pointsApi,
  });

  final ListApi api;
  final SeriesApi seriesApi;
  final PointsApi pointsApi;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final List<Series> _series = [];

  /// Yüklenen son sayfa; 0 ise henüz hiçbir şey gelmedi.
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(1);
  }

  Future<void> _load(int page) async {
    if (_loading) return;
    _loading = true;

    try {
      final result = await widget.api.fetch(page: page);

      if (page == 1) _series.clear();

      _series.addAll(result.series);
      _page = page;
      _lastPage = result.lastPage;
      _error = null;
    } catch (e) {
      _error = '$e';
    }

    _loading = false;

    if (mounted) {
      setState(() {});
    }
  }

  /// Dizi ekranından dönünce liste yenilenir; dizi çıkarılmış olabilir.
  Future<void> _openSeries(int id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeriesScreen(
          api: widget.seriesApi,
          pointsApi: widget.pointsApi,
          listApi: widget.api,
          seriesId: id,
        ),
      ),
    );

    await _load(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(Texts.get('list.title')),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_page == 0) {
      return Center(
        child: _error == null
            ? CircularProgressIndicator(color: AppConfig.accentColor)
            : Text(_error!, textAlign: TextAlign.center),
      );
    }

    if (_series.isEmpty) {
      return Center(child: Text(Texts.get('list.empty')));
    }

    return NotificationListener<ScrollNotification>(
      // Sona yaklaşınca sıradaki sayfa istenir.
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300 && _page < _lastPage) {
          _load(_page + 1);
        }

        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: 130 / 225,
        ),
        itemCount: _series.length,
        itemBuilder: (_, index) => GestureDetector(
          onTap: () => _openSeries(_series[index].id),
          child: FittedBox(
            alignment: Alignment.topCenter,
            child: SeriesPoster(series: _series[index]),
          ),
        ),
      ),
    );
  }
}