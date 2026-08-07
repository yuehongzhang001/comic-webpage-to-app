import 'package:go_router/go_router.dart';

import 'features/comic_detail/presentation/comic_detail_page.dart';
import 'features/import_comic/presentation/import_comic_page.dart';
import 'features/library/presentation/archived_library_page.dart';
import 'features/library/presentation/library_page.dart';
import 'features/reader/presentation/chapter_reader_page.dart';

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
