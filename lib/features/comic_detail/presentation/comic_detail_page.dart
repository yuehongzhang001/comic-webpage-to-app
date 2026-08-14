import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../app_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../domain/chapter.dart';
import '../../../domain/chapter_parse_status.dart';
import '../../../domain/comic.dart';
import '../../../domain/comic_progress.dart';
import '../../../providers.dart';

class ComicDetailPage extends ConsumerStatefulWidget {
  const ComicDetailPage({required this.comicId, super.key});

  final String comicId;

  @override
  ConsumerState<ComicDetailPage> createState() => _ComicDetailPageState();
}

class _ComicDetailPageState extends ConsumerState<ComicDetailPage>
    with RouteAware {
  Comic? _comic;
  List<Chapter> _chapters = [];
  bool _loading = true;
  bool _refreshing = false;
  bool _archiving = false;
  bool _deleting = false;
  StreamSubscription<Comic?>? _comicSub;
  StreamSubscription<List<Chapter>>? _chaptersSub;
  ComicProgress? _progress;
  StreamSubscription<ComicProgress?>? _progressSub;
  final _itemScrollController = ItemScrollController();
  bool _didAutoScroll = false;

  /// False while another route (the reader) is on top of this one. The
  /// database streams keep delivering, but repainting for them would be pure
  /// waste — see [_applyOrDefer].
  bool _visible = true;

  /// Set when an update arrived while covered, so the page catches up in one
  /// rebuild on the way back instead of not at all.
  bool _missedUpdate = false;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(comicRepositoryProvider);
    // Watch the DB directly rather than reloading on navigation return —
    // pushReplacement (e.g. the reader's "next chapter" button) resolves the
    // original push's Future before the new chapter's write actually lands,
    // so a reload triggered by that Future would race the write.
    _comicSub = repo.watchComic(widget.comicId).listen((comic) {
      if (!mounted) return;
      _comic = comic;
      _loading = false;
      _applyOrDefer();
    });
    _chaptersSub = repo.watchChapters(widget.comicId).listen((chapters) {
      if (!mounted) return;
      _chapters = chapters;
      _applyOrDefer();
    });
    _progressSub = repo.watchProgress(widget.comicId).listen((progress) {
      if (!mounted) return;
      _progress = progress;
      _applyOrDefer();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of<void>(context);
    if (route != null) routeObserver.subscribe(this, route);
  }

  /// Repaints for a stream update, or notes it for later if this page is
  /// currently buried under the reader. The state fields are already updated
  /// either way, so a deferred update loses nothing but the frame.
  void _applyOrDefer() {
    if (!_visible) {
      _missedUpdate = true;
      return;
    }
    setState(() {});
  }

  @override
  void didPushNext() => _visible = false;

  @override
  void didPopNext() {
    _visible = true;
    if (!_missedUpdate) return;
    _missedUpdate = false;
    setState(() {});
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _comicSub?.cancel();
    _chaptersSub?.cancel();
    _progressSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshChapters() async {
    final comic = _comic;
    if (comic == null) return;
    setState(() => _refreshing = true);
    try {
      await ref.read(comicRepositoryProvider).refreshChapters(comic);
    } on ComicParseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.userMessage)));
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _archiveComic() async {
    final comic = _comic;
    if (comic == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('归档漫画'),
        content: const Text('归档后会清空本漫画已下载的图片缓存，下次阅读需要重新加载。确定要归档吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('归档'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _archiving = true);
    final repo = ref.read(comicRepositoryProvider);
    try {
      await repo.setArchived(comic.id, true);
      await ref.read(chapterImageRepositoryProvider).evictComicImages(comic.id);
    } finally {
      if (mounted) setState(() => _archiving = false);
    }
  }

  Future<void> _unarchiveComic() async {
    final comic = _comic;
    if (comic == null) return;
    await ref.read(comicRepositoryProvider).setArchived(comic.id, false);
  }

  Future<void> _deleteComic() async {
    final comic = _comic;
    if (comic == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除漫画'),
        content: Text('确定要删除《${comic.title}》吗？这会同时清空已下载的图片缓存，且无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _deleting = true);
    final repo = ref.read(comicRepositoryProvider);
    // Evict cached image bytes before deleting — the delete cascades away
    // the chapter rows this needs to look up which images belong to it.
    await ref.read(chapterImageRepositoryProvider).evictComicImages(comic.id);
    await repo.deleteComic(comic.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final comic = _comic;
    if (comic == null) {
      return const Scaffold(body: Center(child: Text('漫画不存在')));
    }

    _maybeAutoScrollToLastRead();

    return Scaffold(
      appBar: AppBar(
        title: Text(comic.title),
        actions: [
          IconButton(
            icon: _archiving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(comic.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined),
            onPressed: _archiving
                ? null
                : (comic.isArchived ? _unarchiveComic : _archiveComic),
            tooltip: comic.isArchived ? '取消归档' : '归档并清空缓存',
          ),
          IconButton(
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: _refreshing ? null : _refreshChapters,
            tooltip: '刷新目录',
          ),
          IconButton(
            icon: _deleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
            onPressed: _deleting ? null : _deleteComic,
            tooltip: '删除并清空缓存',
          ),
        ],
      ),
      body: _chapters.isEmpty
          ? const Center(child: Text('没有章节'))
          : ScrollablePositionedList.builder(
              itemCount: _chapters.length,
              itemScrollController: _itemScrollController,
              itemBuilder: (context, index) {
                final chapter = _chapters[index];
                return ListTile(
                  title: Text(chapter.title),
                  subtitle: Text(_statusLabel(chapter)),
                  trailing: chapter.id == _progress?.chapterId
                      ? const Icon(Icons.bookmark, color: Colors.blue, size: 18)
                      : null,
                  onTap: () => context.push(
                    '/comic/${comic.id}/reader/${chapter.id}',
                  ),
                );
              },
            ),
    );
  }

  /// Scrolls the chapter list to the comic's current chapter once, the first
  /// time both the progress and the chapters have loaded. Runs from `build`
  /// (guarded by `_didAutoScroll`) rather than the stream listeners, since
  /// either stream can emit first and this only needs to fire once.
  void _maybeAutoScrollToLastRead() {
    if (_didAutoScroll || _chapters.isEmpty) return;
    final lastReadId = _progress?.chapterId;
    if (lastReadId == null) return;
    final index = _chapters.indexWhere((c) => c.id == lastReadId);
    if (index < 0) return;

    _didAutoScroll = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _itemScrollController.jumpTo(index: index);
    });
  }

  String _statusLabel(Chapter chapter) {
    switch (chapter.parseStatus) {
      case ChapterParseStatus.notParsed:
        return '未解析';
      case ChapterParseStatus.parsing:
        return '解析中...';
      case ChapterParseStatus.parsed:
        return '已解析';
      case ChapterParseStatus.failed:
        return '解析失败，点击重试';
      case ChapterParseStatus.expired:
        return '链接可能已失效';
    }
  }
}
