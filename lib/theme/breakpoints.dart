// Copyright (C) 2026-2027 mathiiiiiis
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

const sonoMediumMinWidth = 600.0;
const sonoExpandedMinWidth = 1024.0;

enum SonoWindowClass { compact, medium, expanded }

SonoWindowClass windowClassForWidth(double width) {
  if (width >= sonoExpandedMinWidth) return SonoWindowClass.expanded;
  if (width >= sonoMediumMinWidth) return SonoWindowClass.medium;
  return SonoWindowClass.compact;
}

class SonoWindowScope extends StatelessWidget {
  final Widget child;

  const SonoWindowScope({required this.child, super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SonoWindow(
      windowClass: windowClassForWidth(constraints.maxWidth),
      child: child,
    ),
  );
}

class SonoWindow extends InheritedWidget {
  final SonoWindowClass windowClass;

  const SonoWindow({
    required this.windowClass,
    required super.child,
    super.key,
  });

  static SonoWindowClass of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SonoWindow>()!.windowClass;

  @override
  bool updateShouldNotify(SonoWindow oldWidget) =>
      windowClass != oldWidget.windowClass;
}
