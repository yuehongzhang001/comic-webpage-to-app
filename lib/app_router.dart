import 'package:go_router/go_router.dart';

import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/comic_detail/presentation/comic_detail_page.dart';
import 'features/import_comic/presentation/import_comic_page.dart';
import 'features/library/presentation/archived_library_page.dart';
import 'features/library/presentation/library_page.dart';
import 'features/reader/presentation/chapter_reader_page.dart';
import 'features/sync/presentation/sync_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LibraryPage(),
    ),
    GoRoute(
      path: '/import',
      builder: (context, state) => const ImportComicPage(),
    ),
    GoRoute(
      path: '/archived',
      builder: (context, state) => const ArchivedLibraryPage(),
    ),
    GoRoute(
      path: '/sync',
      builder: (context, state) => const SyncPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/comic/:comicId',
      builder: (context, state) => ComicDetailPage(
        comicId: state.pathParameters['comicId']!,
      ),
    ),
    GoRoute(
      path: '/comic/:comicId/reader/:chapterId',
      builder: (context, state) => ChapterReaderPage(
        comicId: state.pathParameters['comicId']!,
        chapterId: state.pathParameters['chapterId']!,
      ),
    ),
  ],
);
