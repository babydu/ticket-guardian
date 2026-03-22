import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_page.dart';
import '../../features/auth/login_page.dart';
import '../../features/search/search_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/ticket/ticket_detail_page.dart';
import '../../features/ticket/ticket_edit_page.dart';
import '../../features/image_edit/image_edit_page.dart';
import '../../features/tag/tag_manage_page.dart';
import '../../features/collection/collection_manage_page.dart';
import '../../features/trash/trash_page.dart';
import '../../features/backup/backup_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/member/member_page.dart';
import '../../features/help/help_feedback_page.dart';

class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String search = '/search';
  static const String profile = '/profile';
  static const String ticketDetail = '/ticket/:id';
  static const String ticketEdit = '/ticket/:id/edit';
  static const String ticketNew = '/ticket/new';
  static const String tagManage = '/tags';
  static const String collectionManage = '/collections';
  static const String trash = '/trash';
  static const String backup = '/backup';
  static const String settings = '/settings';
  static const String member = '/member';
  static const String help = '/help';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.search,
      name: 'search',
      builder: (context, state) => const SearchPage(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      name: 'profile',
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: '/ticket/new',
      name: 'ticketNew',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final images = extra?['images'] as List<String>?;
        return TicketEditPage(images: images);
      },
    ),
    GoRoute(
      path: '/ticket/:id',
      name: 'ticketDetail',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TicketDetailPage(ticketId: id);
      },
    ),
    GoRoute(
      path: '/ticket/:id/edit',
      name: 'ticketEdit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TicketEditPage(ticketId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.tagManage,
      name: 'tagManage',
      builder: (context, state) => const TagManagePage(),
    ),
    GoRoute(
      path: AppRoutes.collectionManage,
      name: 'collectionManage',
      builder: (context, state) => const CollectionManagePage(),
    ),
    GoRoute(
      path: AppRoutes.trash,
      name: 'trash',
      builder: (context, state) => const TrashPage(),
    ),
    GoRoute(
      path: AppRoutes.backup,
      name: 'backup',
      builder: (context, state) => const BackupPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.member,
      name: 'member',
      builder: (context, state) => const MemberPage(),
    ),
    GoRoute(
      path: AppRoutes.help,
      name: 'help',
      builder: (context, state) => const HelpFeedbackPage(),
    ),
    GoRoute(
      path: '/image-edit',
      name: 'imageEdit',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return ImageEditPage(
          imagePath: extra['imagePath'] as String,
          ticketId: extra['ticketId'] as String,
          imageId: extra['imageId'] as String,
        );
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Error')),
    body: Center(
      child: Text('Page not found: ${state.uri.path}'),
    ),
  ),
);
