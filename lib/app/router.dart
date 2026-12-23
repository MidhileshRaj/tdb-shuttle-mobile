import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/home/presentation/screens/home_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
}

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
  // Unknown links (e.g. malformed deep links) land on a friendly page
  // instead of a crash or blank screen.
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(),
    body: MessageView(
      icon: Icons.link_off_rounded,
      title: 'Page not found',
      message: "This link doesn't match anything in the app.",
      actionLabel: 'Go to home',
      onAction: () => context.go(AppRoutes.home),
    ),
  ),
);
