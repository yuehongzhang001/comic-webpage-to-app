import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/comic.dart';
import '../../../providers.dart';

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('书架'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync_outlined),
            tooltip: '云同步',
            onPressed: () => context.push('/sync'),
          ),
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: '已归档',
            onPressed: () => context.push('/archived'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/import'),
        child: const Icon(Icons.add),
      ),
      body: library.when(
        data: (comics) => comics.isEmpty
            ? const Center(child: Text('书架是空的，点击右下角添加漫画'))
            : _LibraryGrid(comics: comics),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('加载失败: $e')),
      ),
    );
  }
}

class _LibraryGrid extends StatelessWidget {
  const _LibraryGrid({required this.comics});

  final List<Comic> comics;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: comics.length,
      itemBuilder: (context, index) {
        final comic = comics[index];
        return _ComicCard(comic: comic);
      },
    );
  }
}

class _ComicCard extends StatelessWidget {
  const _ComicCard({required this.comic});

  final Comic comic;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/comic/${comic.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: comic.coverUrl == null
                  ? Container(color: Colors.grey.shade300)
                  : CachedNetworkImage(
                      imageUrl: comic.coverUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey.shade200),
                      errorWidget: (context, url, error) =>
                          Container(color: Colors.grey.shade300, child: const Icon(Icons.broken_image)),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            comic.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
