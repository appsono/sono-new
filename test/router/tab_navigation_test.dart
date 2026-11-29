import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sono/router/tab_navigation.dart';

GoRouter _router() => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => shell,
      branches: [
        for (final tab in ['home', 'search'])
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/$tab',
                builder: (_, _) => Text('$tab root'),
                routes: [
                  GoRoute(
                    path: 'album/:id',
                    builder: (_, s) =>
                        Text('$tab album ${s.pathParameters['id']}'),
                  ),
                ],
              ),
            ],
          ),
      ],
    ),
    GoRoute(path: '/settings', builder: (_, _) => const Text('settings')),
  ],
);

void main() {
  testWidgets('prefixes the open tab', (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.pushInTab('/album/1');
    await tester.pumpAndSettle();
    expect(find.text('home album 1'), findsOneWidget);

    router.go('/search');
    await tester.pumpAndSettle();
    router.pushInTab('/album/2');
    await tester.pumpAndSettle();
    expect(find.text('search album 2'), findsOneWidget);
  });

  testWidgets('keeps the tab after earlier pushed', (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.pushInTab('/album/1');
    await tester.pumpAndSettle();
    router.pushInTab('/album/2');
    await tester.pumpAndSettle();
    expect(find.text('home album 2'), findsOneWidget);
  });

  testWidgets('leaves the path alone outside a tab', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('root')),
        GoRoute(
          path: '/album/:id',
          builder: (_, s) => Text('album ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.pushInTab('/album/3');
    await tester.pumpAndSettle();
    expect(find.text('album 3'), findsOneWidget);
  });
}
