import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../models/story.dart';

class StoryRepository {
  Future<List<Story>> load({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedRaw = prefs.getString(AppConstants.cacheKey);
    final cachedAt = prefs.getInt(AppConstants.cacheTimeKey) ?? 0;
    final isFresh = DateTime.now().millisecondsSinceEpoch - cachedAt <
        AppConstants.cacheTtl.inMilliseconds;

    if (!forceRefresh && cachedRaw != null && isFresh) {
      try {
        return Story.listFromJsonString(cachedRaw);
      } catch (_) {
        // کش خراب بود؛ می‌رویم سراغ شبکه.
      }
    }

    try {
      final response = await http
          .get(Uri.parse(AppConstants.storiesUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final stories = Story.listFromJsonString(body);
        if (stories.isNotEmpty) {
          await prefs.setString(AppConstants.cacheKey, body);
          await prefs.setInt(
              AppConstants.cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
          return stories;
        }
      }
    } catch (_) {
      // خطای شبکه؛ از کش استفاده می‌کنیم.
    }

    if (cachedRaw != null) {
      try {
        return Story.listFromJsonString(cachedRaw);
      } catch (_) {
        // کش هم خراب بود؛ نمونه‌های داخلی.
      }
    }

    return sampleStories();
  }

  List<Story> sampleStories() => const [
        Story(
          id: 'sample-1',
          title: 'اتاق شماره ۹',
          author: 'اعجاز',
          genre: 'وحشت روان‌شناختی',
          date: '',
          readMinutes: 2,
          summary: 'اتاقی که نباید وجود داشته باشد، اما کلیدش دست توست.',
          content:
              'چراغ راهرو با تأخیر روشن شد. مردی که پشت در ایستاده بود، کلید را دو بار چرخاند و بعد یادش آمد که کلیدی در کار نیست.\n\nاتاق شماره ۹ بوی رنگ تازه می‌داد، در حالی که هیچ‌کس این طبقه را رنگ نکرده بود. تخت مرتب بود، پرده کنار رفته، و روی میز کوچک کنار پنجره یک لیوان آب بود که هنوز سرد بود.\n\nاو کیفش را زمین گذاشت و همان لحظه صدای خنده‌ی زنی از دیوار آمد؛ نه از اتاق بغلی، از خودِ دیوار. صاف و آرام، مثل کسی که دارد با خودش حرف می‌زند.\n\nصبح روز بعد، مسئول هتل دفتر را ورق زد و گفت: «شماره ۹؟ ما طبقه‌ی نهم نداریم آقا.»',
        ),
        Story(
          id: 'sample-2',
          title: 'آخرین قطار',
          author: 'اعجاز',
          genre: 'علمی‌تخیلی دارک',
          date: '',
          readMinutes: 2,
          summary: 'قطاری بی‌راننده، مسافرانی که مقصدشان یک ایستگاه است.',
          content:
              'قطار ساعت دو و هفده دقیقه از ایستگاه خارج شد، در حالی که هیچ راننده‌ای در کابین نبود.\n\nمسافران آرام بودند. همه یک بلیت در دست داشتند و همه مقصدشان یک ایستگاه بود: «توقف نهایی». هیچ‌کس نمی‌دانست کجاست.\n\nاو پنجره را پاک کرد و بیرون را دید؛ شهری که تکرار می‌شد، کوچه به کوچه، چراغ به چراغ. بعد یادش آمد که این مسیر را قبلاً رفته است.\n\nاعلان آمد: «مسافران گرامی، شما در ایستگاه خودتان پیاده نمی‌شوید. لطفاً در جای خود بمانید.» و او تنها کسی بود که بلند شد.',
        ),
      ];
}
