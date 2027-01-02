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

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sono/router/routes.dart';

extension TabNavigation on GoRouter {
  Future<T?> pushInTab<T extends Object?>(String route) {
    //uri ignores pushed, first segment is open tab
    final tab =
        routerDelegate.currentConfiguration.uri.pathSegments.firstOrNull;
    final prefix = SonoRoutes.tabs.contains(tab) ? '/$tab' : '';
    return push<T>('$prefix$route');
  }
}

extension ContextTabNavigation on BuildContext {
  Future<T?> pushInTab<T extends Object?>(String route) =>
      GoRouter.of(this).pushInTab<T>(route);
}
