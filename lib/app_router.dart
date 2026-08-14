import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/comic_detail/presentation/comic_detail_page.dart';
import 'features/import_comic/presentation/import_comic_page.dart';
import 'features/library/presentation/archived_library_page.dart';
import 'features/library/presentation/library_page.dart';
import 'features/reader/presentation/chapter_reader_page.dart';
import 'features/sync/presentation/sync_page.dart';

/// Lets a page tell whether it's on top or buried under a pushed route.
///
/// Pages here watch the database directly, and those streams keep firing while
/// the page is covered — the reader writes read-progress to `chapters` every
/// time the user crosses a page boundary, which would rebuild the chapter list
/// on the detail page underneath it, inside the reader's frame budget, for a
/// page nobody can see. [RouteAware.didPushNext]/[RouteAware.didPopNext] are
/// what let a page hold those updates until it's visible again.
final routeObserver = RouteObserver<ModalRoute<void>>();

final appRouter = GoRouter(
  initialLocation: '/',
  observers: [routeObserver],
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
