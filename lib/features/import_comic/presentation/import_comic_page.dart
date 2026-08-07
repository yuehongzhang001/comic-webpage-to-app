import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../providers.dart';
import '../../../sources/models/parsed_comic.dart';

class ImportComicPage extends ConsumerStatefulWidget {
  const ImportComicPage({super.key});

  @override
  ConsumerState<ImportComicPage> createState() => _ImportComicPageState();
}

class _ImportComicPageState extends ConsumerState<ImportComicPage> {
  final _urlController = TextEditingController();
  bool _loading = false;
  String? _error;
  ParsedComic? _preview;
  String? _previewUrl;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _preview = null;
    });

    try {
      final parsed = await ref.read(comicRepositoryProvider).preview(url);
      setState(() {
        _preview = parsed;
        _previewUrl = url;
      });
    } on ComicParseException catch (e) {
      setState(() => _error = e.userMessage);
    } catch (e) {
      setState(() => _error = '解析失败: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final preview = _preview;
    final url = _previewUrl;
    if (preview == null || url == null) return;

    setState(() => _loading = true);
    try {
      final comic = await ref.read(comicRepositoryProvider).saveComic(url, preview);
      if (mounted) context.pushReplacement('/comic/${comic.id}');
    } on ComicParseException catch (e) {
      setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;

    return Scaffold(
      appBar: AppBar(title: const Text('添加漫画')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: '漫画目录页 URL',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _analyze(),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loading ? null : _analyze,
                child: const Text('分析'),
              ),
              const SizedBox(height: 16),
              if (_loading) const Center(child: CircularProgressIndicator()),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              if (preview != null) _PreviewCard(preview: preview),
              if (preview != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    child: const Text('保存到书架'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview});

  final ParsedComic preview;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (preview.coverUrl != null)
              Center(
                child: Image.network(preview.coverUrl!, height: 180),
              ),
            const SizedBox(height: 8),
            Text(preview.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('共 ${preview.chapters.length} 话'),
          ],
        ),
      ),
    );
  }
}
