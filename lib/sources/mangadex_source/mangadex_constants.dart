/// All MangaDex-specific endpoints and knobs live here so the adapter body
/// stays readable and future API changes touch a single file.
class MangaDexConstants {
  const MangaDexConstants._();

  static const apiBase = 'https://api.mangadex.org';

  static const hosts = {'mangadex.org', 'www.mangadex.org', 'api.mangadex.org'};

  /// Preferred translated-language order when a manga has multiple.
  static const preferredLanguages = ['en'];

  static const coverBase = 'https://uploads.mangadex.org/covers';

  static Uri mangaInfo(String mangaId) => Uri.parse('$apiBase/manga/$mangaId');

  static Uri mangaFeed(String mangaId, {int limit = 500, int offset = 0}) {
    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
      'order[chapter]': 'asc',
      'contentRating[]': 'safe',
    };
    final query = StringBuffer();
    params.forEach((key, value) {
      if (query.isNotEmpty) query.write('&');
      query.write('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value)}');
    });
    for (final lang in preferredLanguages) {
      query.write('&translatedLanguage%5B%5D=$lang');
    }
    return Uri.parse('$apiBase/manga/$mangaId/feed?$query');
  }

  static Uri atHomeServer(String chapterId) =>
      Uri.parse('$apiBase/at-home/server/$chapterId');
}
