import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_provider.dart';
import '../../data/models/story.dart';
import '../../data/repositories/story_repository.dart';
import '../reader/reader_page.dart';
import '../settings/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Story>> _stories;

  @override
  void initState() {
    super.initState();
    _stories = context.read<StoryRepository>().load();
  }

  Future<void> _refresh() async {
    final future = context.read<StoryRepository>().load(forceRefresh: true);
    setState(() => _stories = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اعجاز'),
        actions: [
          IconButton(
            tooltip: 'ظاهر',
            icon: const Icon(Icons.tune),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Story>>(
        future: _stories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final stories = snapshot.data ?? const <Story>[];
          if (stories.isEmpty) {
            return const Center(child: Text('هنوز داستانی منتشر نشده است.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: stories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _StoryTile(story: stories[index]),
            ),
          );
        },
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  final Story story;
  const _StoryTile({required this.story});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress =
        context.select<SettingsProvider, double>((s) => s.progressOf(story.id));

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ReaderPage(story: story)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              story.title,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '${story.author} · ${story.genre} · ${story.readMinutes} دقیقه',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (story.summary.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                story.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            if (progress > 0.02) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: scheme.outlineVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
