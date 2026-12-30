import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../home/home_api.dart';
import '../home/series_poster.dart';
import '../list/list_api.dart';
import '../points/points_api.dart';
import '../series/series_api.dart';
import '../series/series_screen.dart';
import 'category_api.dart';

/// Seçilen kategorinin yayındaki dizileri.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({
    super.key,
    required this.category,
    required this.api,
    required this.seriesApi,
    required this.pointsApi,
    required this.listApi,
  });

  final Category category;
  final CategoryApi api;
  final SeriesApi seriesApi;
  final PointsApi pointsApi;
  final ListApi listApi;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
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
      final result = await widget.api.series(widget.category.id, page: page);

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

  void _openSeries(int id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeriesScreen(
          api: widget.seriesApi,
          pointsApi: widget.pointsApi,
          listApi: widget.listApi,
          seriesId: id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(widget.category.name ?? ''),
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