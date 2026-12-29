import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_provider.dart';
import '../../data/models/story.dart';
import '../../data/repositories/story_repository.dart';
import '../reader/reader_page.dart';
import '../settings/settings_page.dart';
import 'widgets/story_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Story>> _stories;
  final TextEditingController _searchController = TextEditingController();
  int _tabIndex = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _stories = context.read<StoryRepository>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = context.read<StoryRepository>().load(forceRefresh: true);
    setState(() => _stories = future);
    await future;
  }

  Future<void> _openReader(Story story) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReaderPage(story: story)),
    );
    // بعد از برگشت، کارت ویژه دوباره انتخاب شود (ممکن است «ادامهٔ مطالعه» شده باشد).
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _tabIndex == 0
            ? _buildLibrary()
            : const SettingsPage(embedded: true),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'کتابخانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'ظاهر',
          ),
        ],
      ),
    );
  }

  Widget _buildLibrary() {
    return FutureBuilder<List<Story>>(
      future: _stories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final stories = snapshot.data ?? const <Story>[];

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
            children: [
              _buildHeader(),
              const SizedBox(height: 22),
              ..._buildBody(context, stories),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اعجاز',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'داستان کوتاه، هر شب یکی',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'به‌روزرسانی',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'جست‌وجو در عنوان، نویسنده یا ژانر',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'پاک کردن',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBody(BuildContext context, List<Story> stories) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = _query.trim();
    final searching = query.isNotEmpty;

    if (stories.isEmpty) {
      return [
        const SizedBox(height: 80),
        Icon(Icons.menu_book_outlined, size: 46, color: scheme.onSurfaceVariant),
        const SizedBox(height: 14),
        Text(
          'هنوز داستانی منتشر نشده است.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Text(
          'برای تلاش دوباره، صفحه را به پایین بکش.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ];
    }

    if (searching) {
      final results = stories
          .where((story) => _matches(story, query))
          .toList(growable: false);

      if (results.isEmpty) {
        return [
          const SizedBox(height: 80),
          Icon(Icons.search_off_rounded, size: 46, color: scheme.onSurfaceVariant),
          const SizedBox(height: 14),
          Text(
            'داستانی با «$query» پیدا نشد.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ];
      }

      return [
        _sectionTitle(theme, 'نتایج جست‌وجو', '${results.length} داستان'),
        for (final story in results) ...[
          _StoryListTile(story: story, onTap: () => _openReader(story)),
          const SizedBox(height: 12),
        ],
      ];
    }

    final featured = _pickFeatured(context, stories);
    final rest =
        stories.where((story) => story.id != featured.id).toList(growable: false);

    return [
      _FeaturedTile(story: featured, onTap: () => _openReader(featured)),
      const SizedBox(height: 26),
      if (rest.isNotEmpty) ...[
        _sectionTitle(theme, 'همه داستان‌ها', '${rest.length} داستان'),
        for (final story in rest) ...[
          _StoryListTile(story: story, onTap: () => _openReader(story)),
          const SizedBox(height: 12),
        ],
      ],
    ];
  }

  Widget _sectionTitle(ThemeData theme, String title, String count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Text(
            count,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  /// اگر داستانی نیمه‌خوانده باشد، همان را کارت ویژه می‌کنیم؛ وگرنه اولی.
  Story _pickFeatured(BuildContext context, List<Story> stories) {
    final settings = context.read<SettingsProvider>();
    for (final story in stories) {
      final progress = settings.progressOf(story.id);
      if (progress > 0.02 && progress < 0.98) return story;
    }
    return stories.first;
  }

  bool _matches(Story story, String query) {
    final haystack = _normalize(
      '${story.title} ${story.author} ${story.genre} ${story.summary}',
    );
    return haystack.contains(_normalize(query));
  }

  /// یکسان‌سازی ی/ك عربی و نیم‌فاصله تا جست‌وجو با هر تایپی جواب بدهد.
  static String _normalize(String value) => value
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('\u200c', ' ')
      .toLowerCase();
}

class _StoryListTile extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;

  const _StoryListTile({required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress =
        context.select<SettingsProvider, double>((s) => s.progressOf(story.id));
    return StoryCard(story: story, progress: progress, onTap: onTap);
  }
}

class _FeaturedTile extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;

  const _FeaturedTile({required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress =
        context.select<SettingsProvider, double>((s) => s.progressOf(story.id));
    return _FeaturedCard(story: story, progress: progress, onTap: onTap);
  }
}

class _FeaturedCard extends StatelessWidget {
  final Story story;
  final double progress;
  final VoidCallback onTap;

  const _FeaturedCard({
    required this.story,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = story.title.trim();
    final letter = title.isEmpty ? 'ع' : title.substring(0, 1);
    final label = progress > 0.02 ? 'ادامهٔ مطالعه' : 'داستان ویژه';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.surfaceContainerHighest],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: scheme.primary.withAlpha(40)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              left: -18,
              bottom: -40,
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 150,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: scheme.onPrimaryContainer.withAlpha(24),
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: scheme.onPrimaryContainer.withAlpha(20),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${story.author} · ${story.genre}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer.withAlpha(190),
                        ),
                      ),
                      if (story.summary.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          story.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer.withAlpha(205),
                            height: 1.7,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Icon(Icons.menu_book_rounded,
                              size: 16, color: scheme.onPrimaryContainer),
                          const SizedBox(width: 6),
                          Text(
                            '${story.readMinutes} دقیقه مطالعه',
                            style: theme.textTheme.labelMedium
                                ?.copyWith(color: scheme.onPrimaryContainer),
                          ),
                          const Spacer(),
                          Icon(Icons.arrow_back_rounded,
                              size: 18, color: scheme.onPrimaryContainer),
                        ],
                      ),
                      if (progress > 0.02) ...[
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            minHeight: 3,
                            backgroundColor: scheme.onPrimaryContainer.withAlpha(30),
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}