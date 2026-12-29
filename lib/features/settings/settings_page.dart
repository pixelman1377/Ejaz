import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/font_catalog.dart';
import '../../core/theme/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  /// وقتی داخل زبانهٔ صفحهٔ خانه نشان داده می‌شود، Scaffold و AppBar جدا نمی‌خواهد.
  final bool embedded;

  const SettingsPage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final content = Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, embedded ? 24 : 8, 20, 40),
        children: [
          if (embedded)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                'ظاهر',
                style: textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          _sectionTitle('حالت نمایش', textTheme),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _modeChip(settings, ThemeMode.system, 'سیستم',
                  Icons.brightness_auto),
              _modeChip(settings, ThemeMode.light, 'روشن', Icons.light_mode),
              _modeChip(settings, ThemeMode.dark, 'تیره', Icons.dark_mode),
            ],
          ),
          const SizedBox(height: 28),
          _sectionTitle('رنگ پوسته', textTheme),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: List.generate(SettingsProvider.palette.length, (index) {
              final selected = settings.seedIndex == index;
              return GestureDetector(
                onTap: () => settings.setSeedIndex(index),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: SettingsProvider.palette[index],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.onSurface : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 28),
          _sectionTitle('فونت', textTheme),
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
          const SizedBox(height: 28),
          _sectionTitle('اندازه متن', textTheme),
          Slider(
            value: settings.textScale.clamp(0.85, 1.5),
            min: 0.85,
            max: 1.5,
            divisions: 13,
            onChanged: settings.setTextScale,
          ),
          _sectionTitle('فاصله خطوط', textTheme),
          Slider(
            value: settings.lineHeight.clamp(1.5, 2.4),
            min: 1.5,
            max: 2.4,
            divisions: 9,
            onChanged: settings.setLineHeight,
          ),
          const SizedBox(height: 20),
          _sectionTitle('پیش‌نمایش', textTheme),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Text(
              'شب بود و باران بی‌صدا می‌بارید. او چراغ را خاموش کرد و به صدای شهر گوش داد.',
              style: readerTextStyle(
                settings.fontKey,
                fontSize: 17 * settings.textScale,
                height: settings.lineHeight,
                color: scheme.onSurface,
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );

    if (embedded) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('ظاهر')),
      body: content,
    );
  }

  Widget _sectionTitle(String title, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
    );
  }

  Widget _modeChip(
    SettingsProvider settings,
    ThemeMode mode,
    String label,
    IconData icon,
  ) {
    return ChoiceChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      selected: settings.themeMode == mode,
      onSelected: (_) => settings.setThemeMode(mode),
    );
  }
}