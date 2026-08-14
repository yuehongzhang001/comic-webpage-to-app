import 'package:flutter/foundation.dart';

import 'package:dio/dio.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../../core/errors/app_exception.dart';
import '../comic_source.dart';
import '../models/parsed_chapter.dart';
import '../models/parsed_comic.dart';
import '../models/parsed_image.dart';
import 'conch_constants.dart';

/// Best-effort adapter for server-rendered comic aggregator sites.
///
/// There is no API — every step fetches and parses plain HTML. Sites in
/// this genre (mirrors of the "conch"/maccms template scraped from
/// `raw/index.html`/`raw/page.html`, and the many other Chinese comic
/// aggregators that share the same basic shape) all follow the same two-page
/// structure: a directory page listing chapters, and a chapter page listing
/// images. So instead of matching a fixed host list or URL shape, this
/// source accepts any http(s) URL (it's registered last, as the catch-all)
/// and parses in two tiers:
///
///  1. Known-template selectors (see [ConchConstants]) — exact and cheap,
///     tried first for the maccms family this was built against.
///  2. A structural heuristic — for everything else, find the list-like
///     container with the most link-items (chapters) or the most
///     lazy-loadable `<img>` elements (chapter images), since a real
///     chapter/image list dwarfs incidental nav/footer/decoration clusters.
///
/// This can't handle sites that render their list via client-side JS with
/// no server-rendered fallback (no WebView execution here) — those need a
/// dynamic-page adapter, which doesn't exist yet ([DynamicPageTimeoutException]
/// is reserved for it).
class ConchSource implements ComicSource {
  ConchSource(this._dio);

  final Dio _dio;

  @override
  String get id => 'conch';

  @override
  bool matches(Uri uri) {
    return (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }

  Future<Document> _fetchDocument(String url, String context) async {
    late final Response<String> response;
    try {
      response = await _dio.get<String>(url);
    } on DioException catch (e) {
      _log(() => '[$context] request failed for $url: ${e.message}');
      throw ComicPageRequestException(e.message ?? 'conch page request failed');
    }
    final body = response.data;
    if (body == null || body.isEmpty) {
      _log(() => '[$context] empty response body for $url');
      throw const ComicPageRequestException('empty response body');
    }
    _log(() => '[$context] fetched $url (${body.length} chars)\n'
        '--- raw html start ---\n$body\n--- raw html end ---');
    return html_parser.parse(body);
  }

  /// `debugPrint` (not `dart:developer.log`) so this actually shows up in
  /// the plain `flutter run` terminal — `developer.log` only surfaces in
  /// DevTools' Logging view. `debugPrint` also chunks long output itself,
  /// so long HTML dumps aren't silently truncated by adb logcat's line cap.
  ///
  /// Debug builds only, and the message is built lazily. These dumps include
  /// whole HTML pages, and `debugPrint` throttles by queueing the remainder
  /// onto later frames via timers on the UI isolate — so left unguarded they
  /// cost main-isolate time in profile builds too, for output nobody reads.
  void _log(String Function() message) {
    if (!kDebugMode) return;
    debugPrint('[ConchSource] ${message()}');
  }

  @override
  Future<ParsedComic> parseComic(String comicUrl) async {
    final document = await _fetchDocument(comicUrl, 'parseComic');

    final title = _extractTitle(document);
    if (title == null || title.isEmpty) {
      throw const ComicInfoNotFoundException();
    }

    final coverUrl = _extractCover(document);

    final chapters = _parseChaptersFromDocument(document, comicUrl);
    if (chapters.isEmpty) {
      throw const ChapterListNotFoundException();
    }

    return ParsedComic(title: title, coverUrl: coverUrl, chapters: chapters);
  }

  @override
  Future<List<ParsedChapter>> parseChapters(String comicUrl) async {
    final document = await _fetchDocument(comicUrl, 'parseChapters');
    final chapters = _parseChaptersFromDocument(document, comicUrl);
    if (chapters.isEmpty) {
      throw const ChapterListNotFoundException();
    }
    return chapters;
  }

  String? _extractTitle(Document document) {
    final known = document.querySelector(ConchConstants.knownTitleSelector)?.text.trim();
    if (known != null && known.isNotEmpty) return known;

    final ogTitle = document
        .querySelector('meta[property="og:title"]')
        ?.attributes['content']
        ?.trim();
    if (ogTitle != null && ogTitle.isNotEmpty) return ogTitle;

    final h1 = document.querySelector('h1')?.text.trim();
    if (h1 != null && h1.isNotEmpty) return h1;

    final pageTitle = document.querySelector('title')?.text.trim();
    if (pageTitle == null || pageTitle.isEmpty) return null;
    // Strip a trailing site name, e.g. "示例漫画标题 - 某某漫画网".
    return pageTitle.split(RegExp(r'[-_|—]')).first.trim();
  }

  String? _extractCover(Document document) {
    final known = document
        .querySelector(ConchConstants.knownCoverSelector)
        ?.attributes['data-original'];
    if (known != null && known.isNotEmpty) return known;

    return document.querySelector('meta[property="og:image"]')?.attributes['content'];
  }

  List<ParsedChapter> _parseChaptersFromDocument(Document document, String comicUrl) {
    final base = Uri.parse(comicUrl);
    final links = _extractChapterAnchors(document);

    return [
      for (var i = 0; i < links.length; i++)
        ParsedChapter(
          title: links[i].text.trim().isNotEmpty
              ? links[i].text.trim()
              : (links[i].attributes['title'] ?? 'Chapter'),
          url: base.resolve(links[i].attributes['href'] ?? '').toString(),
          order: i,
        ),
    ];
  }

  List<Element> _extractChapterAnchors(Document document) {
    final known = document.querySelectorAll(ConchConstants.knownChapterListSelector);
    if (known.isNotEmpty) return known;

    // Heuristic: a real chapter list is almost always rendered as a
    // list-like container (`ul`/`ol`/`div`) whose items are each a single
    // `<a>` (optionally wrapped in one `li`/`span`) — pick whichever such
    // container holds the most items. Nav bars, footers, and tag clouds
    // rarely reach double digits, while chapter lists commonly do.
    List<Element> best = const [];
    for (final container in document.querySelectorAll('ul, ol, div')) {
      final anchors = <Element>[];
      for (final child in container.children) {
        final anchor = _soleAnchorOf(child);
        if (anchor != null) anchors.add(anchor);
      }
      if (anchors.length > best.length) best = anchors;
    }

    if (best.length < ConchConstants.minHeuristicChapterCount) return const [];
    return best;
  }

  /// Returns [element] itself if it's an `<a href>`, or its one-and-only
  /// child if that child is (e.g. `<li><a>...</a></li>`); otherwise null.
  Element? _soleAnchorOf(Element element) {
    Element? candidate;
    if (element.localName == 'a') {
      candidate = element;
    } else if (element.children.length == 1 && element.children.first.localName == 'a') {
      candidate = element.children.first;
    }
    final href = candidate?.attributes['href'];
    if (href == null || href.isEmpty || href.startsWith('#') || href.startsWith('javascript:')) {
      return null;
    }
    return candidate;
  }

  @override
  Future<List<ParsedImage>> parseChapterImages(String chapterUrl) async {
    final document = await _fetchDocument(chapterUrl, 'parseChapterImages');

    final imgs = _extractImageElements(document);
    _log(() =>
      'parseChapterImages: ${imgs.length} <img> candidate(s) after selector/heuristic + '
      'content-keyword filtering:\n${imgs.map((img) => '  <img ${img.attributes}>').join('\n')}',
    );
    if (imgs.isEmpty) {
      throw const ChapterImagesNotFoundException();
    }

    final withOrder = <({String url, int order})>[
      for (var i = 0; i < imgs.length; i++)
        (
          url: _imageUrlOf(imgs[i])!,
          order: int.tryParse(imgs[i].attributes['data-index'] ?? '') ?? i,
        ),
    ]..sort((a, b) => a.order.compareTo(b.order));

    final result = [
      for (final img in withOrder) ParsedImage(url: img.url, order: img.order),
    ];
    _log(() =>
      'parseChapterImages: resolved ${result.length} image(s):\n'
      '${result.map((p) => '  order=${p.order} url=${p.url}').join('\n')}',
    );
    return result;
  }

  List<Element> _extractImageElements(Document document) {
    final known = document.querySelectorAll(ConchConstants.knownImageSelector);
    if (known.isNotEmpty) {
      _log(() =>
          'parseChapterImages: matched known selector '
          '"\${ConchConstants.knownImageSelector}" (\${known.length} elements)');
      return known;
    }

    // Heuristic: chapter pages render every page as one `<img>` in reading
    // order. Keep whichever resolve to a real (non-decoration) URL.
    final all = document.querySelectorAll('img');
    final heuristic = all.where((img) => _imageUrlOf(img) != null).toList();
    _log(() =>
      'parseChapterImages: known selector "${ConchConstants.knownImageSelector}" matched nothing, '
      'falling back to heuristic — ${all.length} <img> total, ${heuristic.length} kept after filtering',
    );
    return heuristic;
  }

  String? _imageUrlOf(Element img) {
    for (final attr in ConchConstants.imageUrlAttributes) {
      final value = img.attributes[attr];
      if (value == null || value.isEmpty || value.startsWith('data:')) continue;
      final lower = value.toLowerCase();
      if (ConchConstants.nonContentImageKeywords.any(lower.contains)) continue;
      return value;
    }
    return null;
  }
}
