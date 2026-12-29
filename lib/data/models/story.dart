import 'dart:convert';

class Story {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String date;
  final int readMinutes;
  final String summary;
  final String content;

  const Story({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.date,
    required this.readMinutes,
    required this.summary,
    required this.content,
  });

  List<String> get paragraphs => content
      .split(RegExp(r'\n\s*\n'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  factory Story.fromJson(Map<String, dynamic> json) {
    final content = (json['content'] ?? '').toString();
    return Story(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'بی‌عنوان').toString(),
      author: (json['author'] ?? 'ناشناس').toString(),
      genre: (json['genre'] ?? 'داستان کوتاه').toString(),
      date: (json['date'] ?? '').toString(),
      readMinutes: int.tryParse('${json['readMinutes'] ?? ''}') ?? _estimate(content),
      summary: (json['summary'] ?? '').toString(),
      content: content,
    );
  }

  static int _estimate(String text) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final minutes = (words / 180).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  static List<Story> listFromJsonString(String source) {
    final decoded = jsonDecode(source);
    final rawList = decoded is Map
        ? (decoded['stories'] as List? ?? const [])
        : (decoded as List? ?? const []);
    return rawList
        .whereType<Map>()
        .map((e) => Story.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
