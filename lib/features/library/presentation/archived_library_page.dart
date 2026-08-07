import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/comic.dart';
import '../../../providers.dart';

/// Lists archived comics. Un-archiving happens from [ComicDetailPage] —
/// tapping a card here just opens the detail page like the main library.
class ArchivedLibraryPage extends ConsumerWidget {
  const ArchivedLibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archived = ref.watch(archivedLibraryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('已归档')),
      body: archived.when(
        data: (comics) => comics.isEmpty
            ? const Center(child: Text('还没有归档的漫画'))
            : _ArchivedGrid(comics: comics),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('加载失败: $e')),
      ),
    );
  }
}

class _ArchivedGrid extends StatelessWidget {
  const _ArchivedGrid({required this.comics});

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
        return _ArchivedComicCard(comic: comic);
      },
    );
  }
}

class _ArchivedComicCard extends StatelessWidget {
  const _ArchivedComicCard({required this.comic});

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
