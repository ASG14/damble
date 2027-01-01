import 'package:go_router/go_router.dart';
import '../core/domain/user/user.dart';
import '../core/navigation/app_shell.dart';
import '../features/classes/presentation/classes_page.dart';
import '../features/accounting/presentation/accounting_page.dart';
import '../features/classes/presentation/screens/class_detail_screen.dart';
import '../features/attendance/presentation/screens/session_attendance_screen.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/enrollments/presentation/screens/class_enrollments_screen.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/users/domain/models/person_kind.dart';
import '../features/users/presentation/screens/user_profile_screen.dart';
import '../features/users/presentation/screens/profile_section_screen.dart';
import '../features/users/domain/models/profile_section.dart';
import '../features/users/presentation/screens/users_list_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
    GoRoute(path: '/users', redirect: (_, __) => '/users/athletes'),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
        GoRoute(
          path: '/users/staff',
          builder: (_, __) => const UsersListScreen(kind: PersonKind.staff),
        ),
        GoRoute(
          path: '/users/coaches',
          builder: (_, __) => const UsersListScreen(kind: PersonKind.coach),
        ),
        GoRoute(
          path: '/users/athletes',
          builder: (_, __) => const UsersListScreen(kind: PersonKind.athlete),
        ),
        GoRoute(
          path: '/users/profile/:id',
          builder: (_, state) => UserProfileScreen(
            id: UserId(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/users/profile/:id/section/:section',
          builder: (_, state) => ProfileSectionScreen(
            id: UserId(state.pathParameters['id']!),
            section: ProfileSection.fromCode(state.pathParameters['section']!),
          ),
        ),
        GoRoute(path: '/classes', builder: (_, __) => const ClassesPage()),
        GoRoute(
          path: '/accounting',
          builder: (_, __) => const AccountingPage(),
        ),
        GoRoute(
          path: '/classes/:classId/enrollments',
          builder: (_, state) => ClassEnrollmentsScreen(
            classId: state.pathParameters['classId']!,
          ),
        ),
        GoRoute(
          path: '/classes/:classId/sessions/:sessionId',
          builder: (_, state) => SessionAttendanceScreen(
            classId: state.pathParameters['classId']!,
            sessionId: state.pathParameters['sessionId']!,
          ),
        ),
        GoRoute(
          path: '/classes/:classId',
          builder: (_, state) => ClassDetailScreen(
            classId: state.pathParameters['classId']!,
          ),
        ),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
      ],
    ),
  ],
);
