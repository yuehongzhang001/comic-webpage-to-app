import 'comic_source.dart';

class ComicSourceRegistry {
  ComicSourceRegistry(this.sources);

  final List<ComicSource> sources;

  ComicSource? findSource(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;

    for (final source in sources) {
      if (source.matches(uri)) return source;
    }
    return null;
  }
}
