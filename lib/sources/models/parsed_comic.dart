import 'parsed_chapter.dart';

class ParsedComic {
  const ParsedComic({
    required this.title,
    required this.chapters,
    this.coverUrl,
  });

  final String title;
  final String? coverUrl;
  final List<ParsedChapter> chapters;
}
