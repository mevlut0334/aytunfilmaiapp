import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/texts.dart';
import '../category/category_api.dart';
import '../category/category_screen.dart';
import '../list/list_api.dart';
import '../list/list_screen.dart';
import '../points/ad_dialog.dart';
import '../points/points_api.dart';
import '../search/search_api.dart';
import '../search/search_screen.dart';
import '../series/series_api.dart';
import '../series/series_screen.dart';
import 'home_api.dart';
import 'series_poster.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.api,
    required this.seriesApi,
    required this.pointsApi,
    required this.listApi,
    required this.categoryApi,
    required this.searchApi,
    required this.onAccount,
  });

  final HomeApi api;
  final SeriesApi seriesApi;
  final PointsApi pointsApi;
  final ListApi listApi;
  final CategoryApi categoryApi;
  final SearchApi searchApi;

  /// Hesap ekranını açar.
  final VoidCallback onAccount;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Slaytlar, satırlar ve kategoriler aynı anda istenir.
  late final Future<(List<Slide>, List<HomeSection>, List<Category>)> _home = (
    widget.api.slides(),
    widget.api.sections(),
    widget.categoryApi.categories(),
  ).wait;

  /// Puan penceresi açılırken ikinci dokunuş ikinci pencere açmasın.
  bool _openingPoints = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.backgroundColor,
        title: Text(
          AppConfig.appName,
          style: TextStyle(color: AppConfig.accentColor),
        ),
        actions: [
          IconButton(
            onPressed: _openPoints,
            icon: const Icon(Icons.monetization_on),
          ),
          IconButton(
            onPressed: _openSearch,
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: _openList,
            icon: const Icon(Icons.bookmarks),
          ),
          IconButton(
            onPressed: widget.onAccount,
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: FutureBuilder<(List<Slide>, List<HomeSection>, List<Category>)>(
        future: _home,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppConfig.accentColor),
            );
          }

          final (slides, sections, categories) = snapshot.data!;

          return ListView(
            children: [
              if (slides.isNotEmpty) _slider(slides),
              if (categories.isNotEmpty) _categories(categories),
              ...sections.map(_section),
            ],
          );
        },
      ),
    );
  }

  /// Yana kaydırılan reklam görselleri.
  Widget _slider(List<Slide> slides) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: PageView.builder(
        itemCount: slides.length,
        itemBuilder: (_, index) => _slide(slides[index]),
      ),
    );
  }

  Widget _slide(Slide slide) {
    return GestureDetector(
      onTap: () => _openLink(slide.linkUrl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: slide.imageUrl,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// Yan yana kategori düğmeleri; sığmazsa yana kaydırılır.
  Widget _categories(List<Category> categories) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(category.name ?? ''),
                onPressed: () => _openCategory(category),
              ),
            ),
        ],
      ),
    );
  }

  /// Linki telefonun tarayıcısında ya da ilgili uygulamada açar.
  Future<void> _openLink(String link) async {
    final uri = Uri.tryParse(link);

    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Bakiyeyi gösterir; izleyici isterse reklam izleyip puan biriktirir.
  Future<void> _openPoints() async {
    if (_openingPoints) return;
    _openingPoints = true;

    try {
      final points = await widget.pointsApi.fetch();

      if (mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AdDialog(api: widget.pointsApi, points: points),
        );
      }
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Texts.get('points.failed'))),
        );
      }
    } finally {
      _openingPoints = false;
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchScreen(
          api: widget.searchApi,
          seriesApi: widget.seriesApi,
          pointsApi: widget.pointsApi,
          listApi: widget.listApi,
        ),
      ),
    );
  }

  void _openList() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListScreen(
          api: widget.listApi,
          seriesApi: widget.seriesApi,
          pointsApi: widget.pointsApi,
        ),
      ),
    );
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryScreen(
          category: category,
          api: widget.categoryApi,
          seriesApi: widget.seriesApi,
          pointsApi: widget.pointsApi,
          listApi: widget.listApi,
        ),
      ),
    );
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
            itemBuilder: (_, index) => GestureDetector(
              onTap: () => _openSeries(section.series[index].id),
              child: SeriesPoster(series: section.series[index]),
            ),
          ),
        ),
      ],
    );
  }
}