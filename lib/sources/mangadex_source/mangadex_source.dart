import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../comic_source.dart';
import '../models/parsed_chapter.dart';
import '../models/parsed_comic.dart';
import '../models/parsed_image.dart';
import 'mangadex_constants.dart';

final _uuidPattern = RegExp(
  r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}',
);

/// Adapter for the public MangaDex JSON API (https://api.mangadex.org).
///
/// Unlike an HTML-scraped source, there is no lazy-load/script-data/WebView
/// fallback chain here — MangaDex serves a documented API meant for
/// third-party readers, so every step is a single JSON request.
class MangaDexSource implements ComicSource {
  MangaDexSource(this._dio);

  final Dio _dio;

  @override
  String get id => 'mangadex';

  @override
  bool matches(Uri uri) {
    if (MangaDexConstants.hosts.contains(uri.host)) return true;
    // Bare UUID typed directly into the "add comic" field.
    return uri.host.isEmpty && _uuidPattern.hasMatch(uri.path) && uri.path == _uuidPattern.stringMatch(uri.path);
  }

  String _extractMangaId(String comicUrl) {
    final match = _uuidPattern.firstMatch(comicUrl);
    if (match == null) {
      throw const InvalidComicUrlException('no manga uuid found in url');
    }
    return match.group(0)!;
  }

  @override
  Future<ParsedComic> parseComic(String comicUrl) async {
    final mangaId = _extractMangaId(comicUrl);

    late final Response<Map<String, dynamic>> infoResponse;
    try {
      infoResponse = await _dio.getUri<Map<String, dynamic>>(
        Uri.parse('${MangaDexConstants.mangaInfo(mangaId)}?includes%5B%5D=cover_art'),
      );
    } on DioException catch (e) {
      throw ComicPageRequestException(e.message ?? 'mangadex request failed');
    }

    final data = infoResponse.data?['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ComicInfoNotFoundException();
    }

    final attributes = data['attributes'] as Map<String, dynamic>? ?? {};
    final title = _pickLocalized(attributes['title'] as Map<String, dynamic>?) ??
        _pickFirstAltTitle(attributes['altTitles'] as List<dynamic>?);
    if (title == null) {
      throw const ComicInfoNotFoundException('manga has no title');
    }

    final relationships = data['relationships'] as List<dynamic>? ?? [];
    final coverFile = relationships
        .cast<Map<String, dynamic>>()
        .firstWhere(
          (r) => r['type'] == 'cover_art',
          orElse: () => const {},
        )['attributes']?['fileName'] as String?;
    final coverUrl = coverFile == null
        ? null
        : '${MangaDexConstants.coverBase}/$mangaId/$coverFile';

    final chapters = await parseChapters(mangaId);

    return ParsedComic(title: title, coverUrl: coverUrl, chapters: chapters);
  }

  @override
  Future<List<ParsedChapter>> parseChapters(String comicUrl) async {
    final mangaId = _extractMangaId(comicUrl);

    late final Response<Map<String, dynamic>> feedResponse;
    try {
      feedResponse = await _dio.getUri<Map<String, dynamic>>(
        MangaDexConstants.mangaFeed(mangaId),
      );
    } on DioException catch (e) {
      throw ComicPageRequestException(e.message ?? 'mangadex feed request failed');
    }

    final rows = feedResponse.data?['data'] as List<dynamic>? ?? [];
    if (rows.isEmpty) {
      throw const ChapterListNotFoundException();
    }

    // MangaDex chapters carry an explicit `chapter` number; sort by it
    // numerically rather than trusting API return order.
    final withNumber = rows.cast<Map<String, dynamic>>().map((row) {
      final attrs = row['attributes'] as Map<String, dynamic>;
      final chapterNum = double.tryParse((attrs['chapter'] as String?) ?? '') ?? 0;
      return (row: row, order: chapterNum);
    }).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return [
      for (var i = 0; i < withNumber.length; i++)
        ParsedChapter(
          title: _chapterTitle(withNumber[i].row['attributes'] as Map<String, dynamic>),
          url: withNumber[i].row['id'] as String,
          order: i,
        ),
    ];
  }

  @override
  Future<List<ParsedImage>> parseChapterImages(String chapterUrl) async {
    // `chapterUrl` here is the chapter UUID (see ParsedChapter.url above).
    final chapterId = _uuidPattern.hasMatch(chapterUrl)
        ? _uuidPattern.stringMatch(chapterUrl)!
        : chapterUrl;

    late final Response<Map<String, dynamic>> athome;
    try {
      athome = await _dio.getUri<Map<String, dynamic>>(
        MangaDexConstants.atHomeServer(chapterId),
      );
    } on DioException catch (e) {
      throw ComicPageRequestException(e.message ?? 'at-home server request failed');
    }

    final baseUrl = athome.data?['baseUrl'] as String?;
    final chapter = athome.data?['chapter'] as Map<String, dynamic>?;
    final hash = chapter?['hash'] as String?;
    final pages = (chapter?['data'] as List<dynamic>?)?.cast<String>() ?? [];

    if (baseUrl == null || hash == null || pages.isEmpty) {
      throw const ChapterImagesNotFoundException();
    }

    return [
      for (var i = 0; i < pages.length; i++)
        ParsedImage(
          url: '$baseUrl/data/$hash/${pages[i]}',
          order: i,
        ),
    ];
  }

  String? _pickLocalized(Map<String, dynamic>? localized) {
    if (localized == null || localized.isEmpty) return null;
    for (final lang in MangaDexConstants.preferredLanguages) {
      if (localized[lang] is String) return localized[lang] as String;
    }
    return localized.values.first as String?;
  }

  String? _pickFirstAltTitle(List<dynamic>? altTitles) {
    if (altTitles == null) return null;
    for (final entry in altTitles) {
      final localized = _pickLocalized(entry as Map<String, dynamic>);
      if (localized != null) return localized;
    }
    return null;
  }

  String _chapterTitle(Map<String, dynamic> attrs) {
    final chapterNum = attrs['chapter'] as String?;
    final title = attrs['title'] as String?;
    if (chapterNum != null && title != null && title.isNotEmpty) {
      return 'Ch. $chapterNum — $title';
    }
    if (chapterNum != null) return 'Ch. $chapterNum';
    return title ?? 'Chapter';
  }
}
