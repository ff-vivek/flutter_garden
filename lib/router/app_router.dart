import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Screens
import 'package:flutter_garden/presentation/screens/home/splash_screen.dart';
import 'package:flutter_garden/presentation/screens/home/quote_screen.dart';
import 'package:flutter_garden/presentation/screens/join/join_game_screen.dart';
import 'package:flutter_garden/presentation/screens/trees/trees_screen.dart';
import 'package:flutter_garden/presentation/screens/lobby/lobby_screen.dart';
import 'package:flutter_garden/presentation/screens/game/game_screen.dart';
import 'package:flutter_garden/presentation/screens/admin/admin_dashboard.dart';
import 'package:flutter_garden/presentation/screens/review_screen.dart';
import 'package:flutter_garden/presentation/screens/results_screen.dart';
import 'package:flutter_garden/presentation/screens/performance/performance_demo_screen.dart';
import 'package:flutter_garden/presentation/screens/performance/heavy_render_demo_screen.dart';
import 'package:flutter_garden/router/app_routes.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: HomePage()),
      ),
      GoRoute(
        path: AppRoutes.scan,
        name: 'scan',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ScannerPage()),
      ),
      GoRoute(
        path: AppRoutes.trees,
        name: 'trees',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: TreesPage()),
      ),
      GoRoute(
        path: AppRoutes.lobby,
        name: 'lobby',
        pageBuilder: (context, state) {
          final code = state.uri.queryParameters['code'];
          return NoTransitionPage(child: GameLobbyPage(gameCode: code));
        },
      ),
      GoRoute(
        path: AppRoutes.game,
        name: 'game',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: GameScreen()),
      ),
      GoRoute(
        path: AppRoutes.admin,
        name: 'admin',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminDashboard()),
      ),
      GoRoute(
        path: AppRoutes.review,
        name: 'review',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ReviewScreen()),
      ),
      GoRoute(
        path: AppRoutes.results,
        name: 'results',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ResultsScreen()),
      ),
      GoRoute(
        path: AppRoutes.performanceDemo,
        name: 'performanceDemo',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: PerformanceDemoScreen()),
      ),
      GoRoute(
        path: AppRoutes.heavyRenderDemo,
        name: 'heavyRenderDemo',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: HeavyRenderDemoScreen()),
      ),
    ],
  );
}

// AppRoutes moved to router/app_routes.dart to avoid circular imports.
