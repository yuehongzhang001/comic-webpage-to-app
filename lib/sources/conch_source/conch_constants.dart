/// Selectors and tuning knobs for [ConchSource].
///
/// The "conch" (maccms-templated) aggregator family is matched exactly by
/// [knownChapterListSelector]/[knownImageSelector] — these come straight
/// from `raw/index.html`/`raw/page.html` and are tried first since they're
/// unambiguous. Every other site is handled by the heuristic fallback in
/// [ConchSource], which reuses the constants below to stay reasonably
/// precise without hardcoding a second site's markup.
class ConchConstants {
  const ConchConstants._();

  /// Known-template comic title.
  static const knownTitleSelector = '.hl-dc-title';

  /// Known-template comic cover.
  static const knownCoverSelector = '.hl-dc-pic .hl-item-thumb';

  /// Known-template chapter list.
  static const knownChapterListSelector = '#hl-plays-list a.module-play-list-link';

  /// Known-template chapter page images.
  static const knownImageSelector = '.img-wrap img[data-src]';

  /// A list-like container needs at least this many link-items before the
  /// heuristic fallback trusts it as a chapter list — below this, it's more
  /// likely a nav/footer link cluster than a table of contents.
  static const minHeuristicChapterCount = 4;

  /// Attributes checked (in priority order) for an `<img>`'s real URL.
  /// Lazy-load attributes come first because most templates leave `src`
  /// blank/placeholder until the image scrolls into view.
  static const imageUrlAttributes = [
    'data-src',
    'data-original',
    'data-echo',
    'data-lazy-src',
    'data-actualsrc',
    'src',
  ];

  /// Substrings that mark an `<img>` as chrome (logo/icon/ad) rather than
  /// page content, when falling back to a page-wide `<img>` scan.
  static const nonContentImageKeywords = [
    'logo',
    'icon',
    'favicon',
    'avatar',
    'qrcode',
    'banner',
    'sprite',
  ];
}
