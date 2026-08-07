import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/auth_exception.dart';
import '../../../providers.dart';

class SyncPage extends ConsumerStatefulWidget {
  const SyncPage({super.key});

  @override
  ConsumerState<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends ConsumerState<SyncPage> {
  bool _syncing = false;
  String? _statusMessage;
  bool _statusIsError = false;
  DateTime? _lastSyncedAt;
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadAccountInfo();
  }

  Future<void> _loadAccountInfo() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final email = await tokenStorage.readEmail();
    final lastSyncMillis = await tokenStorage.readLastSyncMillis();
    if (!mounted) return;
    setState(() {
      _email = email;
      _lastSyncedAt =
          lastSyncMillis == null ? null : DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
    });
  }

  Future<void> _sync() async {
    setState(() {
      _syncing = true;
      _statusMessage = null;
    });
    try {
      final result = await ref.read(syncRepositoryProvider).runFullSync();
      setState(() {
        _statusIsError = false;
        _statusMessage =
            '同步完成：拉取 ${result.pulledComics} 部漫画、${result.pulledProgress} 条进度；'
            '推送 ${result.pushedComics} 部漫画、${result.pushedProgress} 条进度';
        _lastSyncedAt = result.syncedAt;
      });
    } on AuthException catch (e) {
      setState(() {
        _statusIsError = true;
        _statusMessage = e.userMessage;
      });
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).logout();
    if (mounted) setState(() => _email = null);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('云同步')),
      body: SafeArea(
        child: authState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('加载失败: $e')),
          data: (isLoggedIn) {
            if (!isLoggedIn) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('登录后即可将收藏与阅读进度同步到云端。'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        await context.push('/login');
                        _loadAccountInfo();
                      },
                      child: const Text('登录'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () async {
                        await context.push('/register');
                        _loadAccountInfo();
                      },
                      child: const Text('注册新账号'),
                    ),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('已登录：${_email ?? "未知邮箱"}'),
                  const SizedBox(height: 8),
                  Text(
                    _lastSyncedAt == null ? '尚未同步过' : '上次同步：$_lastSyncedAt',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _syncing ? null : _sync,
                    child: _syncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('立即同步'),
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _statusMessage!,
                      style: TextStyle(color: _statusIsError ? Colors.red : null),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Text(
                    '提示：删除本地漫画不会从云端移除，如需从云端移除请使用归档。',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Spacer(),
                  TextButton(onPressed: _logout, child: const Text('退出登录')),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
