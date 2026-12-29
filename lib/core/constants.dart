class AppConstants {
  static const String appName = 'اعجاز';

  /// آدرس فایل JSON داستان‌ها.
  /// بعد از ساخت ریپوی گیت‌هاب، USERNAME و REPO را عوض کن.
    static const String storiesUrl =
      'https://raw.githubusercontent.com/pixelman1377/Ejaz/main/stories.json';

  static const String cacheKey = 'stories_cache_v1';
  static const String cacheTimeKey = 'stories_cache_at';
  static const Duration cacheTtl = Duration(minutes: 30);
}
