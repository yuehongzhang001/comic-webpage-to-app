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

/// How long the scroll has to stay still before the reading position is
/// written.
///
/// The write wakes anything watching the comic's progress (the detail page's
/// bookmark, for one), so it must never land while the user is scrolling.
/// Waiting for the scroll to end covers that; this delay on top coalesces a
/// burst of short flings into one write. The position is also flushed on
/// dispose and when the app is backgrounded, so the most a hard kill can cost
/// is the last page turn.
const _progressSaveDelay = Duration(seconds: 2);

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
  Timer? _progressSaveTimer;
  Timer? _settleTimer;

  /// Topmost visible page. Tracked on every scroll tick, but only written to
  /// the database once the scroll goes quiet — see [_progressSaveDelay].
  int _topIndex = -1;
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
    _progressSaveTimer?.cancel();
    _settleTimer?.cancel();
    _saveProgressNow();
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _saveProgressNow();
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

  /// Keeps the progress write out of the scroll. The write wakes every page
  /// watching the comic's progress, so landing one mid-scroll costs frames in
  /// the middle of a fling; deferring it to the pause after is free.
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _progressSaveTimer?.cancel();
    } else if (notification is ScrollEndNotification) {
      _progressSaveTimer?.cancel();
      _progressSaveTimer = Timer(_progressSaveDelay, _saveProgressNow);
    }
    return false;
  }

  void _goToNextChapter() {
    final next = _nextChapter;
    if (next == null) return;
    context.pushReplacement('/comic/${widget.comicId}/reader/${next.id}');
  }

  void _saveProgressNow() {
    if (_topIndex >= 0) _saveProgress(_topIndex);
  }

  void _saveProgress(int index) {
    final chapter = _chapter;
    if (chapter == null) return;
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

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: ScrollablePositionedList.builder(
        itemCount: _images.length,
        itemScrollController: _itemScrollController,
        itemPositionsListener: _itemPositionsListener,
        itemBuilder: (context, index) => _ReaderImage(
          image: _images[index],
          pageNumber: index + 1,
        ),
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
