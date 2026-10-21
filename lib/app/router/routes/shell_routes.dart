import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../features/home/presentation/pages/home_page.dart';
import '../../../features/home/presentation/pages/discover_page.dart';
import '../../../features/grounds/presentation/pages/grounds_page.dart';
import '../../../features/matches/presentation/pages/matches_page.dart';
import '../../../features/sports_profile/presentation/pages/sports_profile_page.dart';

final RouteBase appShellRoute = StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) {
    return AppShell(navigationShell: navigationShell);
  },
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.sports,
          builder: (context, state) => const DiscoverPage(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.grounds,
          builder: (context, state) => const GroundsPage(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.matches,
          builder: (context, state) => const MatchesPage(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.player,
          builder: (context, state) => const SportsProfilePage(),
        ),
      ],
    ),
  ],
);
