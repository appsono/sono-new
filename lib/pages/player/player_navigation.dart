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
import 'package:sono/router/tab_navigation.dart';

void closePlayerAndOpen(BuildContext context, String route) {
  final navigator = Navigator.of(context);
  final router = GoRouter.of(context);
  final player = ModalRoute.of(context);
  Future.microtask(() {
    if (player != null && player.isActive) {
      //also closes a sheet still open on top of the player
      navigator.popUntil((r) => r == player);
      navigator.pop();
    }
    router.pushInTab(route);
  });
}
