// Copyright (C) 2026 mathiiiiiis
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sono/pages/app_shell.dart';
import 'package:sono/pages/settings/settings_page.dart';
import 'package:sono/providers/core_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => AppShell(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) {
          final scanner = ref.read(libraryScannerProvider);
          return SettingsPage(
            db: ref.read(databaseProvider),
            onRescan: () => scanner.scan(force: true),
            scanProgress: scanner.progress,
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
