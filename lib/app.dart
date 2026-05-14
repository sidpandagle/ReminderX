import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/permissions.dart';
import 'core/theme.dart';
import 'features/create_edit/create_edit_screen.dart';
import 'features/home/home_screen.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const PermissionGate(child: HomeScreen()),
    ),
    GoRoute(
      path: '/create',
      builder: (context, state) => const CreateEditScreen(),
    ),
  ],
);

class RemXApp extends StatelessWidget {
  const RemXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'RemX',
      theme: appTheme,
      routerConfig: _router,
    );
  }
}
