
import 'package:flutter/material.dart';

void main() => runApp(const AnimeZoneApp());

const Color azBlue = Color(0xFF1688E8);
const Color azNavy = Color(0xFF10151D);
const Color azPanel = Color(0xFF1B2430);

class AnimeZoneApp extends StatefulWidget {
  const AnimeZoneApp({super.key});
  @override
  State<AnimeZoneApp> createState() => _AnimeZoneAppState();
}

class _AnimeZoneAppState extends State<AnimeZoneApp> {
  ThemeMode themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    final light = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: azBlue, brightness: Brightness.light),
      scaffoldBackgroundColor: const Color(0xFFF3F5F8),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF3F5F8), surfaceTintColor: Colors.transparent),
    );
    final dark = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: azBlue, brightness: Brightness.dark, surface: azNavy),
      scaffoldBackgroundColor: azNavy,
      appBarTheme: const AppBarTheme(backgroundColor: azNavy, surfaceTintColor: Colors.transparent),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Anime Zone',
      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: AnimeHomeShell(
          isDark: themeMode == ThemeMode.dark,
          onThemeChanged: (v) => setState(() => themeMode = v ? ThemeMode.dark : ThemeMode.light),
        ),
      ),
    );
  }
}

class Anime {
  const Anime({
    required this.title, required this.jpTitle, required this.genre,
    required this.year, required this.rating, required this.episodes,
    required this.color, required this.synopsis,
  });
  final String title, jpTitle, genre, year, rating, episodes, synopsis;
  final Color color;
}

const animeList = <Anime>[
  Anime(title: 'مغامرة النجوم', jpTitle: 'Hoshi no Bouken', genre: 'مغامرة • خيال', year: '2026', rating: '9.2', episodes: '12', color: Color(0xFF315C91), synopsis: 'رحلة مجموعة من الأصدقاء عبر عوالم غامضة بحثاً عن سر النجوم المفقودة.'),
  Anime(title: 'ظلال الساموراي', jpTitle: 'Samurai of the Dusk', genre: 'أكشن • تاريخي', year: '2025', rating: '8.9', episodes: '24', color: Color(0xFF743E45), synopsis: 'محارب شاب يسعى لاستعادة السلام في أرض مزقتها الصراعات.'),
  Anime(title: 'مدينة الغد', jpTitle: 'Tomorrow City', genre: 'خيال علمي • دراما', year: '2026', rating: '8.7', episodes: '10', color: Color(0xFF286C70), synopsis: 'في مدينة مستقبلية، يكتشف طالب حقيقة النظام الذي يحكم الجميع.'),
  Anime(title: 'أغنية الربيع', jpTitle: 'Spring Melody', genre: 'رومانسي • مدرسي', year: '2024', rating: '8.5', episodes: '13', color: Color(0xFF8A668F), synopsis: 'لقاء غير متوقع يغيّر حياة طالبين ويمنحهما بداية جديدة.'),
  Anime(title: 'مملكة اللهب', jpTitle: 'Flame Kingdom', genre: 'فانتازيا • مغامرة', year: '2025', rating: '9.0', episodes: '26', color: Color(0xFF9A6335), synopsis: 'وريث عرش مفقود يخوض رحلة لاستعادة مملكته وكشف ماضي عائلته.'),
  Anime(title: 'حراس القمر', jpTitle: 'Moon Guardians', genre: 'أكشن • فانتازيا', year: '2026', rating: '8.8', episodes: '8', color: Color(0xFF52618D), synopsis: 'فريق من الحراس يحمي المدينة من مخلوقات تظهر عند اكتمال القمر.'),
];

class AnimeHomeShell extends StatefulWidget {
  const AnimeHomeShell({super.key, required this.isDark, required this.onThemeChanged});
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<AnimeHomeShell> createState() => _AnimeHomeShellState();
}

class _AnimeHomeShellState extends State<AnimeHomeShell> {
  int selectedTab = 0;
  bool searchOpen = false;
  String query = '';
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openAnime(Anime anime) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AnimeDetailsPage(anime: anime)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onOpen: openAnime),
      ExplorePage(onOpen: openAnime),
      const SavedPage(),
      ProfilePage(isDark: widget.isDark, onThemeChanged: widget.onThemeChanged),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: searchOpen
            ? TextField(
                controller: searchController,
                autofocus: true,
                onChanged: (v) => setState(() => query = v),
                decoration: const InputDecoration(hintText: 'ابحث عن أنمي أو حلقة...', border: InputBorder.none),
              )
            : Row(children: [
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(color: azBlue, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 9),
                const Text('Anime Zone', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .2)),
              ]),
        actions: [
          IconButton(
            tooltip: 'بحث',
            onPressed: () => setState(() {
              searchOpen = !searchOpen;
              query = '';
              searchController.clear();
            }),
            icon: Icon(searchOpen ? Icons.close : Icons.search_rounded),
          ),
          if (!searchOpen)
            IconButton(
              tooltip: 'الإشعارات',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage())),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: searchOpen
          ? SearchResults(query: query, onOpen: openAnime)
          : IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 66,
        selectedIndex: selectedTab,
        onDestinationSelected: (v) => setState(() => selectedTab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view), label: 'الأنمي'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'مكتبتي'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF126DBB), Color(0xFF12385F)], begin: Alignment.topRight, end: Alignment.bottomLeft),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(radius: 25, backgroundColor: Colors.white24, child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32)),
                SizedBox(height: 12),
                Text('Anime Zone', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                SizedBox(height: 3),
                Text('عالم الأنمي بين يديك', style: TextStyle(color: Colors.white70)),
              ]),
            ),
            _drawerItem(Icons.home_outlined, 'الرئيسية', () => _selectDrawer(0)),
            _drawerItem(Icons.play_circle_outline, 'آخر الحلقات', () => _selectDrawer(0)),
            _drawerItem(Icons.video_library_outlined, 'قائمة الأنمي', () => _selectDrawer(1)),
            _drawerItem(Icons.local_fire_department_outlined, 'الأكثر مشاهدة', () => _selectDrawer(1)),
            _drawerItem(Icons.calendar_month_outlined, 'أنميات الموسم', () => _selectDrawer(1)),
            _drawerItem(Icons.movie_outlined, 'الأفلام', () => _selectDrawer(1)),
            _drawerItem(Icons.bookmark_border, 'المفضلة', () => _selectDrawer(2)),
            const Spacer(),
            const Divider(height: 1),
            SwitchListTile(
              value: widget.isDark,
              onChanged: widget.onThemeChanged,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('الوضع الداكن'),
            ),
            ListTile(leading: const Icon(Icons.info_outline), title: const Text('حول Anime Zone'), onTap: () => Navigator.pop(context)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback action) => ListTile(
    leading: Icon(icon, size: 22),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    dense: true,
    onTap: action,
  );

  void _selectDrawer(int index) {
    Navigator.pop(context);
    setState(() => selectedTab = index);
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpen});
  final ValueChanged<Anime> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        const SizedBox(height: 4),
        _SectionHeader(title: 'آخر الحلقات', action: 'عرض الكل', onTap: () {}),
        ...List.generate(5, (i) {
          final anime = animeList[i % animeList.length];
          return EpisodeTile(anime: anime, episode: 12 - i, onTap: () => onOpen(anime));
        }),
        const SizedBox(height: 10),
        _SectionHeader(title: 'أضيفت حديثاً', action: 'عرض الكل', onTap: () {}),
        SizedBox(
          height: 208,
          child: ListView.separated(
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: animeList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 11),
            itemBuilder: (_, i) => SizedBox(width: 124, child: AnimePoster(anime: animeList[i], onTap: () => onOpen(animeList[i]))),
          ),
        ),
        const SizedBox(height: 10),
        _SectionHeader(title: 'الأكثر شعبية', action: 'عرض الكل', onTap: () {}),
        SizedBox(
          height: 208,
          child: ListView.separated(
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: animeList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 11),
            itemBuilder: (_, i) {
              final anime = animeList[animeList.length - 1 - i];
              return SizedBox(width: 124, child: AnimePoster(anime: anime, onTap: () => onOpen(anime)));
            },
          ),
        ),
        const SizedBox(height: 12),
        _SectionHeader(title: 'أنميات الموسم', action: 'عرض الكل', onTap: () {}),
        ...animeList.take(3).map((a) => CompactAnimeTile(anime: a, onTap: () => onOpen(a))),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, required this.onTap});
  final String title, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(15, 14, 15, 8),
    child: Row(children: [
      Container(width: 4, height: 21, decoration: BoxDecoration(color: azBlue, borderRadius: BorderRadius.circular(5))),
      const SizedBox(width: 8),
      Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
      TextButton(onPressed: onTap, child: Text(action, style: const TextStyle(fontSize: 12))),
    ]),
  );
}

class EpisodeTile extends StatelessWidget {
  const EpisodeTile({super.key, required this.anime, required this.episode, required this.onTap});
  final Anime anime;
  final int episode;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(children: [
        AnimeThumb(anime: anime, width: 112, height: 70),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 5),
          Text('الحلقة $episode', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 3),
          Text('${anime.year}  •  ${anime.genre}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        const SizedBox(width: 6),
        Icon(Icons.play_circle_outline_rounded, color: Theme.of(context).colorScheme.primary, size: 27),
      ]),
    ),
  );
}

class CompactAnimeTile extends StatelessWidget {
  const CompactAnimeTile({super.key, required this.anime, required this.onTap});
  final Anime anime;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: AnimeThumb(anime: anime, width: 54, height: 66),
    title: Text(anime.title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text('${anime.genre} • ${anime.year}'),
    trailing: const Icon(Icons.chevron_left),
  );
}

class AnimeThumb extends StatelessWidget {
  const AnimeThumb({super.key, required this.anime, required this.width, required this.height});
  final Anime anime;
  final double width, height;
  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(9),
      gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [anime.color, const Color(0xFF111927)]),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(children: [
      const Center(child: Icon(Icons.movie_creation_outlined, color: Colors.white70, size: 28)),
      Positioned(left: 5, bottom: 5, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)), child: Text(anime.year, style: const TextStyle(color: Colors.white, fontSize: 9)))),
    ]),
  );
}

class AnimePoster extends StatelessWidget {
  const AnimePoster({super.key, required this.anime, required this.onTap});
  final Anime anime;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Stack(children: [
        Positioned.fill(child: AnimeThumb(anime: anime, width: double.infinity, height: double.infinity)),
        Positioned(top: 6, right: 6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3), decoration: BoxDecoration(color: Colors.black.withOpacity(.72), borderRadius: BorderRadius.circular(5)), child: Row(children: [const Icon(Icons.star, color: Colors.amber, size: 11), const SizedBox(width: 2), Text(anime.rating, style: const TextStyle(color: Colors.white, fontSize: 10))]))),
      ])),
      const SizedBox(height: 6),
      Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
      Text('${anime.year} • ${anime.episodes} حلقة', maxLines: 1, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10)),
    ]),
  );
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key, required this.onOpen});
  final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(14), children: [
    const Text('قائمة الأنمي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5),
    const Text('تصفح الأنميات واكتشف عناوين جديدة.'),
    const SizedBox(height: 14),
    Wrap(spacing: 7, runSpacing: 7, children: ['الكل', 'أكشن', 'مغامرة', 'رومانسي', 'دراما', 'خيال علمي', 'فانتازيا'].map((e) => Chip(label: Text(e))).toList()),
    const SizedBox(height: 8),
    ...animeList.map((a) => CompactAnimeTile(anime: a, onTap: () => onOpen(a))),
  ]);
}

class SearchResults extends StatelessWidget {
  const SearchResults({super.key, required this.query, required this.onOpen});
  final String query;
  final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) {
    final results = animeList.where((a) => '${a.title} ${a.jpTitle} ${a.genre}'.toLowerCase().contains(query.toLowerCase())).toList();
    if (query.trim().isEmpty) return const Center(child: Text('اكتب اسم الأنمي للبحث'));
    if (results.isEmpty) return const Center(child: Text('لا توجد نتائج مطابقة'));
    return ListView(children: results.map((a) => CompactAnimeTile(anime: a, onTap: () => onOpen(a))).toList());
  }
}

class AnimeDetailsPage extends StatelessWidget {
  const AnimeDetailsPage({super.key, required this.anime});
  final Anime anime;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(anime.title)),
    body: ListView(children: [
      Container(height: 205, decoration: BoxDecoration(gradient: LinearGradient(colors: [anime.color, azNavy])), child: const Center(child: Icon(Icons.movie_creation_outlined, color: Colors.white70, size: 76))),
      Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(anime.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        Text(anime.jpTitle, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        Wrap(spacing: 7, children: [
          Chip(label: Text(anime.year)),
          Chip(label: Text(anime.genre)),
          Chip(avatar: const Icon(Icons.star, color: Colors.amber, size: 15), label: Text(anime.rating)),
        ]),
        const SizedBox(height: 8),
        Text(anime.synopsis),
        const SizedBox(height: 15),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerPage())), icon: const Icon(Icons.play_arrow), label: const Text('ابدأ المشاهدة'))),
        const SizedBox(height: 18),
        const Text('الحلقات', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        ...List.generate(int.tryParse(anime.episodes) ?? 12, (i) => ListTile(
          leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Text('${i + 1}')),
          title: Text('الحلقة ${i + 1}'),
          subtitle: const Text('مصدر الفيديو غير مربوط بعد'),
          trailing: const Icon(Icons.play_circle_outline),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerPage())),
        )),
        const SizedBox(height: 18),
        const Text('التعليقات', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const Text('سجّل الدخول لإضافة تعليق ومشاركة رأيك.'),
      ])),
    ]),
  );
}

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مشاهدة الحلقة')),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: double.infinity, height: 205, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.play_circle_outline, color: Colors.white, size: 72)),
      const SizedBox(height: 18),
      const Text('مشغل Anime Zone', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('سيعمل تشغيل الفيديو عبر الإنترنت بعد ربط مصدر بث قانوني ورابط الحلقة.', textAlign: TextAlign.center),
      const SizedBox(height: 15),
      const Wrap(spacing: 8, children: [Chip(label: Text('الجودة حسب المصدر')), Chip(label: Text('الترجمة عند توفرها'))]),
    ]))),
  );
}

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Padding(padding: EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.bookmark_border, size: 62, color: azBlue),
    SizedBox(height: 12),
    Text('مكتبتك في مكان واحد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    SizedBox(height: 7),
    Text('سجّل الدخول لحفظ المفضلة وقائمة المشاهدة وسجل الحلقات.', textAlign: TextAlign.center),
  ])));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.isDark, required this.onThemeChanged});
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 48)),
    const SizedBox(height: 12),
    const Center(child: Text('مرحباً بك في Anime Zone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
    const SizedBox(height: 18),
    FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم تفعيل تسجيل الدخول عند ربط خدمة المصادقة.'))), icon: const Icon(Icons.login), label: const Text('تسجيل الدخول')),
    const SizedBox(height: 14),
    SwitchListTile(value: isDark, onChanged: onThemeChanged, secondary: const Icon(Icons.dark_mode_outlined), title: const Text('الوضع الداكن')),
    const ListTile(leading: Icon(Icons.settings_outlined), title: Text('الإعدادات')),
    const ListTile(leading: Icon(Icons.info_outline), title: Text('حول التطبيق')),
  ]);
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الإشعارات')), body: const Center(child: Text('لا توجد إشعارات حالياً')));
}
