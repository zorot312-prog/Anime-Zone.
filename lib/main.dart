import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const AnimeZoneApp());

const bg = Color(0xFF080B19);
const panel = Color(0xFF171C35);
const purple = Color(0xFF7544D8);
const purple2 = Color(0xFF9B70FF);

class Anime {
  final int id;
  final String title, originalTitle, image, synopsis, year, score, episodes, genres;
  const Anime({required this.id, required this.title, required this.originalTitle,
    required this.image, required this.synopsis, required this.year,
    required this.score, required this.episodes, required this.genres});
  factory Anime.fromJson(Map<String, dynamic> j) {
    final images = j['images']?['webp'] ?? j['images']?['jpg'] ?? {};
    final genreList = (j['genres'] as List? ?? []).map((e) => e['name'].toString()).toList();
    return Anime(
      id: j['mal_id'] ?? 0,
      title: (j['title'] ?? j['title_english'] ?? 'بدون عنوان').toString(),
      originalTitle: (j['title_japanese'] ?? '').toString(),
      image: (images['large_image_url'] ?? images['image_url'] ?? '').toString(),
      synopsis: (j['synopsis'] ?? 'لا تتوفر نبذة لهذا الأنمي حالياً.').toString(),
      year: (j['year'] ?? j['aired']?['prop']?['from']?['year'] ?? '—').toString(),
      score: (j['score'] ?? '—').toString(),
      episodes: (j['episodes'] ?? '—').toString(),
      genres: genreList.join(' • '),
    );
  }
}

class AnimeRepository {
  static Future<List<Anime>> load() async {
    final all = <Anime>[];
    for (var page = 1; page <= 2; page++) {
      final uri = Uri.parse('https://api.jikan.moe/v4/top/anime?page=$page&limit=25&filter=bypopularity');
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) throw Exception('تعذر جلب قائمة الأنميات (${response.statusCode})');
      final rows = (jsonDecode(response.body)['data'] as List);
      all.addAll(rows.map((e) => Anime.fromJson(e as Map<String, dynamic>)));
      if (page == 1) await Future.delayed(const Duration(seconds: 1));
    }
    final unique = <int, Anime>{};
    for (final a in all) { if (a.image.isNotEmpty) unique[a.id] = a; }
    return unique.values.take(50).toList();
  }
}

class AnimeZoneApp extends StatefulWidget {
  const AnimeZoneApp({super.key});
  @override State<AnimeZoneApp> createState() => _AnimeZoneAppState();
}
class _AnimeZoneAppState extends State<AnimeZoneApp> {
  ThemeMode mode = ThemeMode.dark;
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'Anime Zone', themeMode: mode,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.light)),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark, surface: bg),
      appBarTheme: const AppBarTheme(backgroundColor: bg, surfaceTintColor: Colors.transparent)),
    home: Directionality(textDirection: TextDirection.rtl, child: MainShell(
      isDark: mode == ThemeMode.dark, onTheme: (v) => setState(() => mode = v ? ThemeMode.dark : ThemeMode.light))),
  );
}

class MainShell extends StatefulWidget {
  final bool isDark; final ValueChanged<bool> onTheme;
  const MainShell({super.key, required this.isDark, required this.onTheme});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  late Future<List<Anime>> future;
  int tab = 0; bool search = false; String query = '';
  final searchController = TextEditingController();
  @override void initState() { super.initState(); future = AnimeRepository.load(); }
  @override void dispose() { searchController.dispose(); super.dispose(); }
  void open(Anime a) => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(anime: a)));
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: search ? TextField(controller: searchController, autofocus: true, onChanged: (v) => setState(() => query = v),
        decoration: const InputDecoration(hintText: 'ابحث عن أنمي...', border: InputBorder.none))
        : const Text('Anime Zone', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .2)),
      leading: Builder(builder: (c) => IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(c).openDrawer())),
      actions: [
        IconButton(icon: Icon(search ? Icons.close : Icons.search), onPressed: () => setState(() {
          search = !search; query = ''; searchController.clear();
        })),
        IconButton(icon: const Icon(Icons.notifications_none), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()))),
      ]),
    drawer: _drawer(),
    body: FutureBuilder<List<Anime>>(future: future, builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (snap.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.wifi_off, size: 48), const SizedBox(height: 12), Text('${snap.error}', textAlign: TextAlign.center),
        const SizedBox(height: 12), FilledButton(onPressed: () => setState(() => future = AnimeRepository.load()), child: const Text('إعادة المحاولة'))
      ])));
      final items = snap.data!;
      if (search) return SearchPage(items: items, query: query, onOpen: open);
      return IndexedStack(index: tab, children: [
        HomePage(items: items, onOpen: open),
        ExplorePage(items: items, onOpen: open),
        const SavedPage(),
        ProfilePage(isDark: widget.isDark, onTheme: widget.onTheme),
      ]);
    }),
    bottomNavigationBar: NavigationBar(height: 66, selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view), label: 'الأقسام'),
        NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'المكتبة'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
      ]),
  );
  Widget _drawer() => Drawer(backgroundColor: const Color(0xFF10142A), child: SafeArea(child: Column(children: [
    const SizedBox(height: 24), const CircleAvatar(radius: 38, backgroundColor: purple, child: Icon(Icons.person, size: 42)),
    const SizedBox(height: 10), const Text('Anime Zone', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
    const Text('مرحباً بك في عالم الأنمي', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 22),
    _drawerItem(Icons.home, 'الرئيسية', 0), _drawerItem(Icons.video_library, 'جميع الأنميات', 1),
    _drawerItem(Icons.local_fire_department, 'الأكثر شعبية', 1), _drawerItem(Icons.movie, 'الأفلام', 1),
    _drawerItem(Icons.bookmark, 'قائمتي', 2), const Spacer(),
    SwitchListTile(value: widget.isDark, onChanged: widget.onTheme, secondary: const Icon(Icons.dark_mode), title: const Text('الوضع الداكن')),
    const ListTile(leading: Icon(Icons.info_outline), title: Text('حول التطبيق')),
  ])));
  Widget _drawerItem(IconData icon, String label, int index) => ListTile(leading: Icon(icon), title: Text(label),
    onTap: () { Navigator.pop(context); setState(() => tab = index); });
}

class HomePage extends StatelessWidget {
  final List<Anime> items; final ValueChanged<Anime> onOpen;
  const HomePage({super.key, required this.items, required this.onOpen});
  @override Widget build(BuildContext context) {
    final featured = items.isNotEmpty ? items.first : null;
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      if (featured != null) Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 12), child: GestureDetector(
        onTap: () => onOpen(featured), child: ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(height: 225,
          child: Stack(fit: StackFit.expand, children: [
            AnimeImage(url: featured.image),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xEE080B19)], stops: [0.25, 1]))),
            Positioned(right: 16, bottom: 18, left: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('اختيار مميز', style: TextStyle(color: purple2, fontWeight: FontWeight.bold)),
              Text(featured.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              Text(featured.genres, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 9), FilledButton.icon(onPressed: () => onOpen(featured), icon: const Icon(Icons.play_arrow), label: const Text('التفاصيل')),
            ]))
          ])))),
      SectionTitle('أحدث الأنميات'),
      PosterRail(items: items.take(15).toList(), onOpen: onOpen),
      SectionTitle('الأكثر شعبية'),
      PosterRail(items: items.skip(15).take(15).toList(), onOpen: onOpen),
      SectionTitle('قائمة الأنمي'),
      ...items.skip(30).map((a) => AnimeListTile(anime: a, onTap: () => onOpen(a))),
    ]);
  }
}

class SectionTitle extends StatelessWidget {
  final String title; const SectionTitle(this.title, {super.key});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 9),
    child: Row(children: [Container(width: 4, height: 21, decoration: BoxDecoration(color: purple2, borderRadius: BorderRadius.circular(5))),
      const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900))]));
}

class PosterRail extends StatelessWidget {
  final List<Anime> items; final ValueChanged<Anime> onOpen;
  const PosterRail({super.key, required this.items, required this.onOpen});
  @override Widget build(BuildContext context) => SizedBox(height: 218, child: ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 14), scrollDirection: Axis.horizontal, itemCount: items.length,
    separatorBuilder: (_, __) => const SizedBox(width: 10),
    itemBuilder: (_, i) => SizedBox(width: 126, child: AnimePoster(anime: items[i], onTap: () => onOpen(items[i])))));
}

class AnimePoster extends StatelessWidget {
  final Anime anime; final VoidCallback onTap;
  const AnimePoster({super.key, required this.anime, required this.onTap});
  @override Widget build(BuildContext context) => InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(child: Stack(fit: StackFit.expand, children: [
      ClipRRect(borderRadius: BorderRadius.circular(10), child: AnimeImage(url: anime.image)),
      Positioned(top: 5, right: 5, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
        child: Row(children: [const Icon(Icons.star, color: Colors.amber, size: 12), const SizedBox(width: 3), Text(anime.score, style: const TextStyle(fontSize: 10, color: Colors.white))])))
    ])),
    const SizedBox(height: 6), Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
    Text('${anime.year} • ${anime.episodes} حلقة', maxLines: 1, style: const TextStyle(fontSize: 10, color: Colors.white60)),
  ]));
}

class AnimeImage extends StatelessWidget {
  final String url; const AnimeImage({super.key, required this.url});
  @override Widget build(BuildContext context) => url.isEmpty
    ? Container(color: panel, child: const Icon(Icons.broken_image_outlined, color: Colors.white54))
    : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: panel,
        child: const Center(child: Icon(Icons.image_not_supported_outlined, color: Colors.white54))));
}

class AnimeListTile extends StatelessWidget {
  final Anime anime; final VoidCallback onTap;
  const AnimeListTile({super.key, required this.anime, required this.onTap});
  @override Widget build(BuildContext context) => ListTile(onTap: onTap,
    leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 55, height: 65, child: AnimeImage(url: anime.image))),
    title: Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text('${anime.genres} • ${anime.year}', maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_left));
}

class ExplorePage extends StatelessWidget {
  final List<Anime> items; final ValueChanged<Anime> onOpen;
  const ExplorePage({super.key, required this.items, required this.onOpen});
  @override Widget build(BuildContext context) => GridView.builder(padding: const EdgeInsets.all(12),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: .57, crossAxisSpacing: 10, mainAxisSpacing: 12),
    itemCount: items.length, itemBuilder: (_, i) => AnimePoster(anime: items[i], onTap: () => onOpen(items[i])));
}
class SearchPage extends StatelessWidget {
  final List<Anime> items; final String query; final ValueChanged<Anime> onOpen;
  const SearchPage({super.key, required this.items, required this.query, required this.onOpen});
  @override Widget build(BuildContext context) {
    if (query.trim().isEmpty) return const Center(child: Text('اكتب اسم الأنمي للبحث'));
    final found = items.where((a) => ('${a.title} ${a.originalTitle}').toLowerCase().contains(query.toLowerCase())).toList();
    return ListView(children: found.map((a) => AnimeListTile(anime: a, onTap: () => onOpen(a))).toList());
  }
}

class DetailsPage extends StatelessWidget {
  final Anime anime; const DetailsPage({super.key, required this.anime});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(anime.title)),
    body: ListView(children: [
      SizedBox(height: 250, child: Stack(fit: StackFit.expand, children: [
        AnimeImage(url: anime.image),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, bg]))),
      ])),
      Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(anime.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        if (anime.originalTitle.isNotEmpty) Text(anime.originalTitle, style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 10),
        Wrap(spacing: 7, children: [Chip(label: Text(anime.year)), Chip(label: Text('${anime.episodes} حلقة')),
          Chip(avatar: const Icon(Icons.star, color: Colors.amber, size: 15), label: Text(anime.score))]),
        Text(anime.genres, style: const TextStyle(color: purple2)),
        const SizedBox(height: 14), const Text('القصة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text(anime.synopsis),
        const SizedBox(height: 18), SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(title: anime.title))),
          icon: const Icon(Icons.play_arrow), label: const Text('مشاهدة الحلقات'))),
        const SizedBox(height: 15), const Text('الحلقات', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        ...List.generate(((int.tryParse(anime.episodes) ?? 1).clamp(1, 24)).toInt(), (i) => ListTile(
          leading: ClipRRect(borderRadius: BorderRadius.circular(7), child: SizedBox(width: 86, height: 54, child: AnimeImage(url: anime.image))),
          title: Text('الحلقة ${i+1}'), subtitle: const Text('تفاصيل الحلقة'), trailing: const Icon(Icons.play_circle_fill, color: purple2),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(title: '${anime.title} - الحلقة ${i+1}'))))),
        const SizedBox(height: 16), const Text('التعليقات', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const Text('سجّل الدخول لإضافة تعليق ومشاركة رأيك.'),
      ]))
    ]));
}

class PlayerPage extends StatelessWidget {
  final String title; const PlayerPage({super.key, required this.title});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)),
    body: Center(child: Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(height: 210, width: double.infinity, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.play_circle_outline, color: Colors.white, size: 72)),
      const SizedBox(height: 15), const Text('مشغل Anime Zone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('واجهة المشغل جاهزة. تشغيل الحلقات يحتاج إلى روابط بث مرخّصة يتم توفيرها وإضافتها من الإدارة.', textAlign: TextAlign.center),
    ]))));
}
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});
  @override Widget build(BuildContext context) => const Center(child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.bookmark_border, size: 60, color: purple2), SizedBox(height: 12),
    Text('مكتبتك في مكان واحد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    Text('ستظهر هنا قائمة الأنميات المحفوظة بعد تفعيل الحساب.', textAlign: TextAlign.center)
  ])));
}
class ProfilePage extends StatelessWidget {
  final bool isDark; final ValueChanged<bool> onTheme;
  const ProfilePage({super.key, required this.isDark, required this.onTheme});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const SizedBox(height: 22), const CircleAvatar(radius: 44, backgroundColor: purple, child: Icon(Icons.person, size: 48)),
    const SizedBox(height: 12), const Center(child: Text('الملف الشخصي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
    const SizedBox(height: 18), FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تسجيل الدخول يحتاج إلى ربط خدمة المصادقة.'))),
      icon: const Icon(Icons.login), label: const Text('تسجيل الدخول')),
    const SizedBox(height: 12), SwitchListTile(value: isDark, onChanged: onTheme, secondary: const Icon(Icons.dark_mode), title: const Text('المظهر الداكن')),
    const ListTile(leading: Icon(Icons.language), title: Text('اللغة العربية')),
    const ListTile(leading: Icon(Icons.notifications), title: Text('الإشعارات')),
    const ListTile(leading: Icon(Icons.info_outline), title: Text('حول التطبيق')),
  ]);
}
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الإشعارات')),
    body: const Center(child: Text('لا توجد إشعارات حالياً')));
}
