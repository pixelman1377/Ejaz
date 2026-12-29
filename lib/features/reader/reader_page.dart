import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/font_catalog.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/models/story.dart';

class ReaderPage extends StatefulWidget {
  final Story story;
  const ReaderPage({super.key, required this.story});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final ScrollController _controller = ScrollController();
  Timer? _saveTimer;
  double _restoreRatio = 0;
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    _restoreRatio = context.read<SettingsProvider>().progressOf(widget.story.id);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restorePosition() {
    if (_restored || !_controller.hasClients) return;
    _restored = true;
    final max = _controller.position.maxScrollExtent;
    if (_restoreRatio > 0 && max > 0) {
      _controller.jumpTo((max * _restoreRatio).clamp(0.0, max));
    }
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    if (max <= 0) return;
    final ratio = (_controller.offset / max).clamp(0.0, 1.0);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<SettingsProvider>().saveProgress(widget.story.id, ratio);
    });
  }

  void _openStyleSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _StyleSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;

    final baseSize = 17.0 * settings.textScale;
    final bodyStyle = readerTextStyle(
      settings.fontKey,
      fontSize: baseSize,
      height: settings.lineHeight,
      color: scheme.onSurface,
    );
    final titleStyle = readerTextStyle(
      settings.fontKey,
      fontSize: baseSize * 1.5,
      height: 1.4,
      color: scheme.onSurface,
      weight: FontWeight.w700,
    );
    final metaStyle = readerTextStyle(
      settings.fontKey,
      fontSize: baseSize * 0.72,
      height: 1.6,
      color: scheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'اندازه و فونت',
            icon: const Icon(Icons.format_size),
            onPressed: _openStyleSheet,
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) {
            _onScroll();
            return false;
          },
          child: SingleChildScrollView(
            controller: _controller,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.story.title, style: titleStyle),
                const SizedBox(height: 10),
                Text(
                  '${widget.story.author} · ${widget.story.genre} · ${widget.story.readMinutes} دقیقه',
                  style: metaStyle,
                ),
                const SizedBox(height: 28),
                for (final paragraph in widget.story.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Text(
                      paragraph,
                      style: bodyStyle,
                      textAlign: TextAlign.justify,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StyleSheet extends StatelessWidget {
  const _StyleSheet();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('اندازه متن', style: textTheme.labelLarge),
            Slider(
              value: settings.textScale.clamp(0.85, 1.5),
              min: 0.85,
              max: 1.5,
              divisions: 13,
              onChanged: settings.setTextScale,
            ),
            const SizedBox(height: 8),
            Text('فاصله خطوط', style: textTheme.labelLarge),
            Slider(
              value: settings.lineHeight.clamp(1.5, 2.4),
              min: 1.5,
              max: 2.4,
              divisions: 9,
              onChanged: settings.setLineHeight,
            ),
            const SizedBox(height: 12),
            Text('فونت', style: textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final font in kFontOptions)
                  ChoiceChip(
                    label: Text(font.label),
                    selected: settings.fontKey == font.key,
                    onSelected: (_) => settings.setFont(font.key),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
