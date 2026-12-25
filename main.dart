import 'package:flutter/material.dart';

void main() => runApp(const AnimeZoneApp());

const navy = Color(0xFF071426);
const panel = Color(0xFF10233D);
const blue = Color(0xFF287BFF);

class AnimeZoneApp extends StatefulWidget {
  const AnimeZoneApp({super.key});
  @override
  State<AnimeZoneApp> createState() => _AnimeZoneAppState();
}

class _AnimeZoneAppState extends State<AnimeZoneApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Anime Zone',
        themeMode: mode,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light), useMaterial3: true),
        darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark, surface: navy), scaffoldBackgroundColor: navy, useMaterial3: true),
        home: Directionality(textDirection: TextDirection.rtl, child: MainShell(isDark: mode == ThemeMode.dark, onThemeChanged: (v) => setState(() => mode = v ? ThemeMode.dark : ThemeMode.light))),
      );
}

class Anime {
  const Anime(this.title, this.subtitle, this.genre, this.year, this.rating, this.episodes, this.color, this.synopsis);
  final String title, subtitle, genre, year, rating, episodes, synopsis;
  final Color color;
}

const catalog = <Anime>[
  Anime('مغامرة النجوم', 'Starbound Chronicle', 'مغامرة • خيال', '2026', '9.2', '12 حلقة', Color(0xFF315C91), 'رحلة مجموعة من الأصدقاء عبر عوالم غامضة بحثاً عن سر النجوم المفقودة.'),
  Anime('ظلال الساموراي', 'Samurai of the Dusk', 'أكشن • تاريخي', '2025', '8.9', '24 حلقة', Color(0xFF743E45), 'محارب شاب يسعى لاستعادة السلام في أرض مزقتها الصراعات.'),
  Anime('مدينة الغد', 'Tomorrow City', 'خيال علمي • دراما', '2026', '8.7', '10 حلقات', Color(0xFF286C70), 'في مدينة مستقبلية، يكتشف طالب حقيقة النظام الذي يحكم الجميع.'),
  Anime('أغنية الربيع', 'Spring Melody', 'رومانسي • مدرسي', '2024', '8.5', '13 حلقة', Color(0xFF8A668F), 'لقاء غير متوقع يغيّر حياة طالبين ويمنحهما بداية جديدة.'),
  Anime('مملكة اللهب', 'Flame Kingdom', 'فانتازيا • مغامرة', '2025', '9.0', 'السلسلة مكتملة', Color(0xFF9A6335), 'وريث عرش مفقود يخوض رحلة لاستعادة مملكته وكشف ماضي عائلته.'),
];

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.isDark, required this.onThemeChanged});
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  bool searching = false;
  String query = '';
  final searchController = TextEditingController();
  @override
  void dispose() { searchController.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final pages = [HomePage(onOpen: openAnime), ExplorePage(onOpen: openAnime), const LibraryPage(), ProfilePage(isDark: widget.isDark, onThemeChanged: widget.onThemeChanged)];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: searching ? TextField(controller: searchController, autofocus: true, decoration: const InputDecoration(hintText: 'ابحث عن أنمي...', border: InputBorder.none), onChanged: (v) => setState(() => query = v)) : const Row(children: [Icon(Icons.play_circle_fill_rounded, color: blue, size: 29), SizedBox(width: 8), Text('Anime Zone', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .2))]),
        actions: [IconButton(tooltip: 'بحث', onPressed: () { setState(() { searching = !searching; query = ''; searchController.clear(); }); }, icon: Icon(searching ? Icons.close : Icons.search)), IconButton(tooltip: 'الإشعارات', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage())), icon: const Icon(Icons.notifications_none_rounded))],
      ),
      body: searching ? SearchPage(query: query, onOpen: openAnime) : IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() { tab = v; searching = false; }), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'), NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'استكشاف'), NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'مكتبتي'), NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي')]),
    );
  }
  void openAnime(Anime anime) => Navigator.push(context, MaterialPageRoute(builder: (_) => AnimeDetailsPage(anime: anime)));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpen});
  final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
    const SizedBox(height: 8),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _FeaturedCard(anime: catalog[0], onTap: () => onOpen(catalog[0]))),
    const SizedBox(height: 24),
    AnimeRail(title: 'أحدث الأنميات', items: catalog, onOpen: onOpen),
    AnimeRail(title: 'الأكثر شعبية', items: catalog.reversed.toList(), onOpen: onOpen),
    AnimeRail(title: 'أنميات الموسم', items: catalog.take(3).toList(), onOpen: onOpen),
    AnimeRail(title: 'الأفلام', items: catalog.skip(2).toList(), onOpen: onOpen),
    AnimeRail(title: 'الأعلى تقييماً', items: catalog, onOpen: onOpen),
    AnimeRail(title: 'الأنميات المكتملة', items: catalog.skip(3).toList(), onOpen: onOpen),
    AnimeRail(title: 'الأنميات القادمة', items: catalog.take(2).toList(), onOpen: onOpen),
  ]);
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.anime, required this.onTap});
  final Anime anime; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: Container(height: 220, decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [anime.color, navy, const Color(0xFF030811)])), child: Stack(children: [Positioned(left: 16, top: 18, child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(.35), size: 76)), Positioned(right: 18, bottom: 18, left: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('اختيار Anime Zone', style: TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(height: 6), Text(anime.title, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)), Text(anime.subtitle, style: const TextStyle(color: Colors.white70)), const SizedBox(height: 12), FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.play_arrow), label: const Text('التفاصيل والمشاهدة'))]))])));
}

class AnimeRail extends StatelessWidget {
  const AnimeRail({super.key, required this.title, required this.items, required this.onOpen});
  final String title; final List<Anime> items; final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: Row(children: [Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))), const Icon(Icons.arrow_back_ios_new, size: 15)])), SizedBox(height: 205, child: ListView.separated(reverse: true, padding: const EdgeInsets.symmetric(horizontal: 16), scrollDirection: Axis.horizontal, itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, i) => SizedBox(width: 126, child: AnimePoster(anime: items[i], onTap: () => onOpen(items[i])))))]);
}

class AnimePoster extends StatelessWidget {
  const AnimePoster({super.key, required this.anime, required this.onTap});
  final Anime anime; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Container(width: double.infinity, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [anime.color, const Color(0xFF101A2B)])), child: Stack(children: [const Center(child: Icon(Icons.movie_creation_outlined, color: Colors.white70, size: 44)), Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.star, color: Colors.amber, size: 12), const SizedBox(width: 3), Text(anime.rating, style: const TextStyle(color: Colors.white, fontSize: 11))])))]))), const SizedBox(height: 7), Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)), Text('${anime.year} • ${anime.genre.split(' • ').first}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)]));
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key, required this.onOpen}); final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [Text('استكشف الأنمي', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('اكتشف عناوين جديدة حسب ذوقك.'), const SizedBox(height: 16), Wrap(spacing: 8, runSpacing: 8, children: ['الكل', 'أكشن', 'مغامرة', 'رومانسي', 'خيال علمي', 'دراما', 'فانتازيا'].map((e) => Chip(label: Text(e))).toList()), const SizedBox(height: 18), GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: catalog.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: .58, crossAxisSpacing: 12, mainAxisSpacing: 12), itemBuilder: (_, i) => AnimePoster(anime: catalog[i], onTap: () => onOpen(catalog[i])))]);
}

class SearchPage extends StatelessWidget {
  const SearchPage({super.key, required this.query, required this.onOpen}); final String query; final ValueChanged<Anime> onOpen;
  @override
  Widget build(BuildContext context) { final results = catalog.where((a) => ('${a.title} ${a.subtitle} ${a.genre}').toLowerCase().contains(query.toLowerCase())).toList(); return query.trim().isEmpty ? const Center(child: Text('اكتب اسم الأنمي للبحث')) : results.isEmpty ? const Center(child: Text('لا توجد نتائج مطابقة')) : ListView(padding: const EdgeInsets.all(16), children: results.map((a) => ListTile(leading: Container(width: 48, height: 62, decoration: BoxDecoration(color: a.color, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.movie, color: Colors.white)), title: Text(a.title), subtitle: Text(a.genre), onTap: () => onOpen(a))).toList()); }
}

class AnimeDetailsPage extends StatelessWidget {
  const AnimeDetailsPage({super.key, required this.anime}); final Anime anime;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(anime.title)), body: ListView(children: [Container(height: 220, decoration: BoxDecoration(gradient: LinearGradient(colors: [anime.color, navy])), child: const Center(child: Icon(Icons.movie_creation_outlined, color: Colors.white70, size: 80))), Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(anime.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)), Text(anime.subtitle, style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 12), Wrap(spacing: 8, children: [Chip(label: Text(anime.year)), Chip(label: Text(anime.genre)), Chip(avatar: const Icon(Icons.star, color: Colors.amber, size: 16), label: Text(anime.rating))]), const SizedBox(height: 12), Text(anime.synopsis), const SizedBox(height: 18), Row(children: [Expanded(child: FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerPage())), icon: const Icon(Icons.play_arrow), label: const Text('ابدأ المشاهدة'))), const SizedBox(width: 10), OutlinedButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ستتوفر المكتبة الشخصية بعد ربط الحساب.'))), child: const Icon(Icons.bookmark_add_outlined))]), const SizedBox(height: 24), Text('الحلقات', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), ...List.generate( anime.episodes == '12 حلقة' ? 12 : 6, (i) => ListTile(leading: CircleAvatar(backgroundColor: panel, child: Text('${i + 1}')), title: Text('الحلقة ${i + 1}'), subtitle: const Text('مصدر الفيديو غير مربوط بعد'), trailing: const Icon(Icons.play_circle_outline), onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أضف رابط بث صالحاً من لوحة الإدارة لتشغيل الحلقة.'))))), const SizedBox(height: 20), Text('التعليقات', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const Text('سجّل الدخول لإضافة تعليق ومشاركة رأيك.')]))]));
}

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مشغل الحلقات')), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.ondemand_video, size: 76, color: blue), const SizedBox(height: 18), Text('مشغل Anime Zone', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8), const Text('هذه نسخة تأسيسية. سيعمل تشغيل الفيديو عبر الإنترنت بعد ربط مصدر بث قانوني ورابط الحلقة.' , textAlign: TextAlign.center), const SizedBox(height: 18), const Wrap(spacing: 8, children: [Chip(label: Text('الجودة حسب المصدر')), Chip(label: Text('ترجمة عند توفرها'))])]))));
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.bookmarks_outlined, size: 64, color: blue), SizedBox(height: 12), Text('مكتبتك في مكان واحد', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('سجّل الدخول لحفظ المفضلة وقائمة المشاهدة وسجل الحلقات.', textAlign: TextAlign.center)])));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.isDark, required this.onThemeChanged}); final bool isDark; final ValueChanged<bool> onThemeChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 48)), const SizedBox(height: 12), const Center(child: Text('مرحباً بك في Anime Zone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))), const SizedBox(height: 18), FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم تفعيل تسجيل الدخول عند ربط خدمة المصادقة.'))), icon: const Icon(Icons.login), label: const Text('تسجيل الدخول')), const SizedBox(height: 18), SwitchListTile(value: isDark, onChanged: onThemeChanged, secondary: const Icon(Icons.dark_mode_outlined), title: const Text('الوضع الليلي')), const ListTile(leading: Icon(Icons.settings_outlined), title: Text('الإعدادات')), const ListTile(leading: Icon(Icons.info_outline), title: Text('حول التطبيق')), const ListTile(leading: Icon(Icons.admin_panel_settings_outlined), title: Text('لوحة الإدارة'), subtitle: Text('للمشرفين المصرح لهم فقط'))]);
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الإشعارات')), body: const Center(child: Text('لا توجد إشعارات حالياً')));
}
