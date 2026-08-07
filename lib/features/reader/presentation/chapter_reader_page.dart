import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../core/errors/app_exception.dart';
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
  Timer? _progressThrottle;
  Timer? _settleTimer;
  int _lastSavedIndex = -1;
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
    _progressThrottle?.cancel();
    _settleTimer?.cancel();
    _saveProgressNow();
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

    final chapters = await _repo.getChapters(widget.comicId);
    final currentIndex = chapters.indexWhere((c) => c.id == chapter.id);
    _nextChapter = (currentIndex >= 0 && currentIndex + 1 < chapters.length)
        ? chapters[currentIndex + 1]
        : null;

    await _repo.markLastRead(widget.comicId, widget.chapterId);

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
      final startIndex = chapter.lastImageIndex.clamp(0, images.length - 1);
      if (startIndex > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _itemScrollController.jumpTo(index: startIndex);
        });
      }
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
    final topIndex = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((a, b) => a.itemLeadingEdge < b.itemLeadingEdge ? a : b)
        .index;

    if (topIndex == _lastSavedIndex) return;
    _lastSavedIndex = topIndex;

    _progressThrottle?.cancel();
    _progressThrottle = Timer(const Duration(milliseconds: 700), () {
      _saveProgress(topIndex);
    });
  }

  void _goToNextChapter() {
    final next = _nextChapter;
    if (next == null) return;
    context.pushReplacement('/comic/${widget.comicId}/reader/${next.id}');
  }

  void _saveProgressNow() {
    if (_lastSavedIndex >= 0) _saveProgress(_lastSavedIndex);
  }

  void _saveProgress(int index) {
    final chapter = _chapter;
    if (chapter == null) return;
    final isRead = _images.isNotEmpty && index >= _images.length - 1;
    _repo.saveProgress(
      chapter.id,
      lastImageIndex: index,
      lastScrollOffset: 0,
      isRead: isRead ? true : null,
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
      itemBuilder: (context, index) {
        final image = _images[index];
        return _ReaderImage(image: image, pageNumber: index + 1);
      },
    );
  }
}

class _ReaderImage extends StatelessWidget {
  const _ReaderImage({required this.image, required this.pageNumber});

  final ComicImage image;
  final int pageNumber;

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
      placeholder: (context, url) => AspectRatio(
        aspectRatio: 0.7,
        child: Container(
          color: Colors.grey.shade900,
          alignment: Alignment.center,
          child: Text('$pageNumber', style: const TextStyle(color: Colors.white38)),
        ),
      ),
      errorWidget: (context, url, error) => AspectRatio(
        aspectRatio: 0.7,
        child: Container(
          color: Colors.grey.shade900,
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, color: Colors.white38),
        ),
      ),
    );
  }
}
