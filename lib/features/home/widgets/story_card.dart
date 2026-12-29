import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/story.dart';

/// کاور مینیمال: حرف اول عنوان روی یک گرادیان تیره.
class StoryCover extends StatelessWidget {
  final Story story;
  final double size;
  final double radius;

  const StoryCover({
    super.key,
    required this.story,
    this.size = 72,
    this.radius = 22,
  });

  static const List<List<Color>> _palettes = [
    [Color(0xFF2E4039), Color(0xFF101412)],
    [Color(0xFF3B3125), Color(0xFF12100C)],
    [Color(0xFF25323F), Color(0xFF0C1014)],
    [Color(0xFF3A2733), Color(0xFF120C10)],
    [Color(0xFF2C3A2A), Color(0xFF0D110C)],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = _palettes[story.title.hashCode.abs() % _palettes.length];
    final title = story.title.trim();
    final letter = title.isEmpty ? 'ع' : title.substring(0, 1);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: palette,
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: Colors.white.withAlpha(16)),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
          color: AppTheme.cream.withAlpha(220),
        ),
      ),
    );
  }
}

/// کارت یک داستان در فهرست: کاور + عنوان + ژانر + خلاصه + نوار پیشرفت.
class StoryCard extends StatelessWidget {
  final Story story;
  final double progress;
  final VoidCallback onTap;

  const StoryCard({
    super.key,
    required this.story,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              StoryCover(story: story, size: 76),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${story.genre} · ${story.readMinutes} دقیقه',
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (story.summary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        story.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ],
                    if (progress > 0.02) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 3,
                          backgroundColor: scheme.outlineVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}