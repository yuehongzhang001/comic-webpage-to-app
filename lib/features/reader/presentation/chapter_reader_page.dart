import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/images/reader_image_cache.dart';
import '../../../domain/chapter.dart';
import '../../../domain/comic_image.dart';
import '../../../features/library/data/comic_repository.dart';
import '../../../providers.dart';

/// How long the user must stay on a chapter before it's treated as their
/// settled reading position — long enough that quickly bouncing through
/// chapters (e.g. skipping back to check something) doesn't trigger a
/// prefetch/evict cycle for a chapter they're not actually stopping on.
const _settleDelay = Duration(seconds: 10);

class ChapterReaderPage extends ConsumerStatefulWidget {
  const ChapterReaderPage({
    required this.comicId,
    required this.chapterId,
    super.key,
  });

  final String comicId;
  final String chapterId;

  @override
  ConsumerState<ChapterReaderPage> createState() => _ChapterReaderPageState();
}

class _ChapterReaderPageState extends ConsumerState<ChapterReaderPage>
    with WidgetsBindingObserver {
  final _itemPositionsListener = ItemPositionsListener.create();
  final _itemScrollController = ItemScrollController();

  Chapter? _chapter;
  List<ComicImage> _images = [];
  bool _loading = true;
  String? _error;
  Timer? _settleTimer;

  /// Topmost visible page. Tracked on every scroll tick, but never written
  /// from there — the database is only touched when this page is about to stop
  /// being visible. See [_saveProgressNow].
  int _topIndex = -1;

  /// What the last write put in the database, so the several events that can
  /// fire back to back (`inactive` then `paused`, `paused` then `dispose`)
  /// collapse into one write.
  String? _savedChapterId;
  int _savedIndex = -1;

  /// Set when this page has already handed the comic over to another chapter,
  /// so [dispose] doesn't write a stale record on top of the new one.
  bool _handedOff = false;

  Chapter? _nextChapter;
  late final ComicRepository _repo;

  @override
  void initState() {
    super.initState();
    // Captured once, up front — dispose() saves progress via this instead of
    // `ref.read`, since `ref` can already be invalid by the time dispose()
    // runs (e.g. a batch unmount when a whole route subtree is torn down).
    _repo = ref.read(comicRepositoryProvider);
    WidgetsBinding.instance.addObserver(this);
    _itemPositionsListener.itemPositions.addListener(_onScroll);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _itemPositionsListener.itemPositions.removeListener(_onScroll);
    _settleTimer?.cancel();
    if (!_handedOff) _saveProgressNow();
    // Hand this chapter's decoded bitmaps back before the next chapter starts
    // filling the (global, ~100 MiB) image cache — otherwise they sit there as
    // LRU entries and squeeze out the pages the reader is actually looking at.
    // The child image widgets are already unmounted by the time a State is
    // disposed, so nothing is still listening to these streams.
    for (final image in _images) {
      ReaderImageCache.evictUrl(image.url);
    }
    super.dispose();
  }

  /// The reading position is written whenever the reader is about to stop
  /// being visible, and only then — never on a timer while the user is
  /// reading.
  ///
  /// All three states are worth saving on, not just [AppLifecycleState.paused]:
  /// pulling down the notification shade, taking a call or opening Control
  /// Centre stops at `inactive` and may never reach `paused` at all. Locking
  /// the screen passes through `inactive` on its way to `paused`, so the two
  /// fire back to back — [_saveProgress] drops the second one.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _saveProgressNow();
      case AppLifecycleState.resumed:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _open({bool forceReparse = false}) async {
    _settleTimer?.cancel();
    setState(() {
      _loading = true;
      _error = null;
    });

    final imageRepo = ref.read(chapterImageRepositoryProvider);

    final chapter = await _repo.getChapter(widget.chapterId);
    final comic = await _repo.getComic(widget.comicId);
    if (chapter == null || comic == null) {
      setState(() {
        _loading = false;
        _error = '章节不存在';
      });
      return;
    }

    final progress = await _repo.getProgress(widget.comicId);
    final chapters = await _repo.getChapters(widget.comicId);
    final currentIndex = chapters.indexWhere((c) => c.id == chapter.id);
    _nextChapter = (currentIndex >= 0 && currentIndex + 1 < chapters.length)
        ? chapters[currentIndex + 1]
        : null;

    try {
      final images = await imageRepo.loadImages(
        chapterId: chapter.id,
        chapterSourceUrl: chapter.sourceUrl,
        comicSourceUrl: comic.sourceUrl,
        forceReparse: forceReparse,
      );
      if (!mounted) return;
      setState(() {
        _chapter = chapter;
        _images = images;
        _loading = false;
      });
      // `progress` was read before this point on purpose: the save below
      // replaces the comic's single progress record, so the stored position
      // only applies if this is the chapter the comic was left on.
      final startIndex =
          (progress?.startIndexFor(chapter.id) ?? 0).clamp(0, images.length - 1);
      if (startIndex > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _itemScrollController.jumpTo(index: startIndex);
        });
      }
      // Claim the chapter straight away rather than waiting for the first
      // scroll to settle — opening a chapter is what makes it the comic's
      // current one, even if the reader backs out without scrolling.
      _topIndex = startIndex;
      _saveProgress(startIndex);
      _settleTimer = Timer(_settleDelay, () {
        if (!mounted) return;
        ref.read(chapterImageRepositoryProvider).onChapterSettled(
              comic: comic,
              chapter: chapter,
            );
      });
    } on ComicParseException catch (e) {
      if (!mounted) return;
      setState(() {
        _chapter = chapter;
        _loading = false;
        _error = e.userMessage;
      });
    }
  }

  void _onScroll() {
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    _topIndex = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((a, b) => a.itemLeadingEdge < b.itemLeadingEdge ? a : b)
        .index;
  }

  void _goToNextChapter() {
    final next = _nextChapter;
    if (next == null) return;
    // Write where this chapter was left, then stand down: the replacement page
    // claims the comic as soon as it opens, and this page's dispose() runs
    // after that — an unguarded save there would put the old chapter back.
    _saveProgressNow();
    _handedOff = true;
    context.pushReplacement('/comic/${widget.comicId}/reader/${next.id}');
  }

  void _saveProgressNow() {
    if (_topIndex >= 0) _saveProgress(_topIndex);
  }

  void _saveProgress(int index) {
    final chapter = _chapter;
    if (chapter == null) return;
    if (chapter.id == _savedChapterId && index == _savedIndex) return;
    _savedChapterId = chapter.id;
    _savedIndex = index;
    _repo.saveProgress(
      widget.comicId,
      chapter.id,
      lastImageIndex: index,
      lastScrollOffset: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chapter = _chapter;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(chapter?.title ?? '', overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重新解析',
            onPressed: _loading ? null : () => _open(forceReparse: true),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _nextChapter == null
          ? null
          : FloatingActionButton(
              onPressed: _goToNextChapter,
              tooltip: '下一章',
              child: const Icon(Icons.skip_next),
            ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _open(forceReparse: true),
              child: const Text('重新解析章节'),
            ),
          ],
        ),
      );
    }
    if (_images.isEmpty) {
      return const Center(
        child: Text('没有找到漫画图片', style: TextStyle(color: Colors.white)),
      );
    }

    return ScrollablePositionedList.builder(
      itemCount: _images.length,
      itemScrollController: _itemScrollController,
      itemPositionsListener: _itemPositionsListener,
      itemBuilder: (context, index) => _ReaderImage(
        image: _images[index],
        pageNumber: index + 1,
      ),
    );
  }
}

class _ReaderImage extends StatelessWidget {
  const _ReaderImage({required this.image, required this.pageNumber});

  final ComicImage image;
  final int pageNumber;

  /// Assumed page shape, used to give the placeholder a plausible height
  /// before the real image is decoded. Sources in this genre are close enough
  /// to it (the one this was built against is 1440x2048, i.e. 0.703) that the
  /// swap doesn't visibly shift anything.
  static const _assumedAspectRatio = 0.7;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: image.url,
      httpHeaders: {
        if (image.referer != null) 'Referer': image.referer!,
        ...image.headers,
      },
      fit: BoxFit.fitWidth,
      width: double.infinity,
      // Decode at display width instead of the source's own resolution: a
      // 1500px-wide page costs ~12 MB decoded, so only ~8 would fit in the
      // image cache at once and scrolling would re-decode constantly.
      memCacheWidth: ReaderImageCache.decodeWidthFor(context),
      placeholder: (context, url) => _box(
        Text('$pageNumber', style: const TextStyle(color: Colors.white38)),
      ),
      errorWidget: (context, url, error) =>
          _box(const Icon(Icons.broken_image, color: Colors.white38)),
    );
  }

  Widget _box(Widget child) => AspectRatio(
        aspectRatio: _assumedAspectRatio,
        child: Container(
          color: Colors.grey.shade900,
          alignment: Alignment.center,
          child: child,
        ),
      );
}
