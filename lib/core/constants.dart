class AppConstants {
  static const String appName = 'اعجاز';

  /// آدرس خام فایل JSON داستان‌ها در مخزن گیت‌هاب.
  /// برای انتشار داستان جدید فقط همین فایل را در مخزن به‌روز کنید؛
  /// اپ خودش در اولین اجرا (یا با کشیدن صفحه به پایین) نسخهٔ تازه را می‌گیرد.
  static const String storiesUrl =
      'https://raw.githubusercontent.com/pixelman1377/Ejaz/main/stories.json';

  static const String cacheKey = 'stories_cache_v1';
  static const String cacheTimeKey = 'stories_cache_at';
  static const Duration cacheTtl = Duration(minutes: 30);
}