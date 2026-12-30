import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../home/home_api.dart';
import '../home/series_poster.dart';
import '../list/list_api.dart';
import '../points/points_api.dart';
import '../series/series_api.dart';
import '../series/series_screen.dart';
import 'search_api.dart';

/// Dizileri ada göre arar.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.api,
    required this.seriesApi,
    required this.pointsApi,
    required this.listApi,
  });

  final SearchApi api;
  final SeriesApi seriesApi;
  final PointsApi pointsApi;
  final ListApi listApi;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<Series> _series = [];

  /// Yazma durunca aramayı başlatır.
  Timer? _wait;

  String _query = '';

  /// Her yeni aramada artar; eski aramanın geç gelen cevabı atılır.
  int _search = 0;

  /// Yüklenen son sayfa; 0 ise henüz hiçbir şey gelmedi.
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 500), () => _start(text));
  }

  void _start(String text) {
    _wait?.cancel();

    final query = text.trim();

    // Aynı metin yeniden aranmaz; hata olduysa tekrar denenebilir.
    if (query == _query && _error == null) return;

    setState(() {
      _query = query;
      _search++;
      _series.clear();
      _page = 0;
      _lastPage = 1;
      _loading = false;
      _error = null;
    });

    if (query.isNotEmpty) {
      _load(1);
    }
  }

  Future<void> _load(int page) async {
    if (_loading) return;
    _loading = true;

    final search = _search;

    try {
      final result = await widget.api.series(_query, page: page);

      if (!mounted || search != _search) return;

      _series.addAll(result.series);
      _page = page;
      _lastPage = result.lastPage;
      _error = null;
    } catch (e) {
      if (!mounted || search != _search) return;

      _error = '$e';
    }

    _loading = false;
    setState(() {});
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
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          cursorColor: AppConfig.accentColor,
          decoration: InputDecoration(
            hintText: Texts.get('search.hint'),
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
          onSubmitted: _start,
        ),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_query.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_page == 0) {
      return Center(
        child: _error == null
            ? CircularProgressIndicator(color: AppConfig.accentColor)
            : Text(_error!, textAlign: TextAlign.center),
      );
    }

    if (_series.isEmpty) {
      return Center(child: Text(Texts.get('search.empty')));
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
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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