import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

/// Keeps the reader's decoded-bitmap memory bounded.
///
/// Comic pages live in three places, not the two `docs/image_caching.md` used
/// to describe: the DB holds URLs, the cache manager holds downloaded bytes,
/// and Flutter's global [ImageCache] holds the *decoded* RGBA bitmaps — 1000
/// entries or 100 MiB, whichever comes first. A full-resolution manga page
/// (~1500x2000) costs ~12 MB decoded, so barely eight fit and scrolling
/// thrashes the cache even though every byte is already on disk.
///
/// Two things keep that in hand, and both have to agree on one number:
///
/// * pages are decoded down to the display width ([decodeWidthFor]);
/// * chapters the reader is done with are evicted explicitly ([evictUrl]).
///
/// The catch is that decoding at a target width wraps the provider in a
/// [ResizeImage], which changes the [ImageCache] key — so the obvious
/// `CachedNetworkImage.evictFromCache(url)` silently misses. Both paths go
/// through this class so the keys always match.
class ReaderImageCache {
  ReaderImageCache._();

  /// Every width pages have been decoded at this run. Normally one entry; a
  /// rotation adds another, and [evictUrl] has to clear all of them or the
  /// bitmaps decoded before the rotation would linger under the old key.
  static final Set<int> _decodeWidths = {};

  /// Width to decode comic pages at, in physical pixels. The reader lays pages
  /// out with [BoxFit.fitWidth], so anything wider than the display is decoded
  /// only to be scaled back down.
  static int decodeWidthFor(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round();
    _decodeWidths.add(width);
    return width;
  }

  /// Drops [url]'s decoded bitmap from the in-memory [ImageCache]. Leaves the
  /// downloaded bytes alone — evicting those is the cache manager's job.
  static void evictUrl(String url) {
    final provider = CachedNetworkImageProvider(url);
    // Covers pages rendered before a decode width was ever computed (i.e. the
    // provider went into the cache unwrapped).
    provider.evict();
    for (final width in _decodeWidths) {
      ResizeImage.resizeIfNeeded(width, null, provider).evict();
    }
  }
}
