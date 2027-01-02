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
import 'package:sono/theme/sizing.dart';
import 'package:sono/theme/tokens.dart';

extension SonoThemeExtension on BuildContext {
  SonoColors get sono => Theme.of(this).extension<SonoThemeData>()!.colors;
  TextTheme get text => Theme.of(this).textTheme;
}

class SonoThemeData extends ThemeExtension<SonoThemeData> {
  final SonoColors colors;

  const SonoThemeData({required this.colors});

  @override
  SonoThemeData copyWith({SonoColors? colors}) =>
      SonoThemeData(colors: colors ?? this.colors);

  @override
  SonoThemeData lerp(SonoThemeData? other, double t) {
    if (other == null) return this;
    //for animated theme switch later
    return other;
  }
}

ThemeData buildSonoTheme(SonoColors colors, {double scale = 1}) {
  final isLight = colors.bgPrimary.computeLuminance() > 0.5;
  final text = _sonoTextTheme(colors, scale);
  return ThemeData(
    brightness: isLight ? Brightness.light : Brightness.dark,
    fontFamily: SonoFonts.primary,
    scaffoldBackgroundColor: colors.bgPrimary,
    colorScheme:
        (isLight ? const ColorScheme.light() : const ColorScheme.dark())
            .copyWith(
              surface: colors.bgContainer,
              onSurface: colors.textPrimary,
              primary: colors.textPrimary,
              secondary: colors.textSecondary,
              error: colors.errorText,
            ),
    canvasColor: colors.bgPrimary,
    cardColor: colors.bgContainer,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.bgContainer,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: SonoSizes.headerHeight,
      titleTextStyle: text.displaySmall,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(
          backgroundColor: colors.bgPrimary,
        ),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(
          backgroundColor: colors.bgPrimary,
        ),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(
          backgroundColor: colors.bgPrimary,
        ),
      },
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.bgContainer,
      indicatorColor: colors.bgSurfaceHover,
      labelTextStyle: WidgetStatePropertyAll(
        text.labelLarge!.copyWith(color: colors.textSecondary),
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.bgContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SonoSizes.borderRadius),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.bgSurface,
      selectedColor: colors.primary,
      labelStyle: text.labelLarge,
      secondaryLabelStyle: text.labelLarge!.copyWith(color: colors.textLight),
      side: BorderSide(color: colors.borderLight10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(SonoSizes.borderRadiusSm),
      ),
      showCheckmark: false,
    ),
    dividerTheme: DividerThemeData(color: colors.borderLight10, thickness: 1),
    sliderTheme: SliderThemeData(
      // ignore: deprecated_member_use
      year2023: false,
      padding: EdgeInsets.zero,
      thumbSize: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? const Size(6, 30)
            : const Size(4, 26),
      ),
      trackHeight: 12,
      activeTrackColor: colors.primary,
      inactiveTrackColor: colors.borderLight20,
      thumbColor: colors.primary,
      disabledThumbColor: colors.textPlaceholder,
      disabledActiveTrackColor: colors.borderLight10,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(colors.textLight),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : colors.borderLight20,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    iconTheme: IconThemeData(color: colors.textSecondary),
    textTheme: text,
    extensions: [
      SonoThemeData(colors: colors),
      SonoSizing(scale: scale),
    ],
  );
}

TextTheme _sonoTextTheme(SonoColors colors, double scale) {
  TextStyle role(String family, double size) => TextStyle(
    fontFamily: family,
    fontSize: size * scale,
    color: colors.textPrimary,
  );

  return TextTheme(
    displayLarge: role(SonoFonts.heading, 38),
    displayMedium: role(SonoFonts.heading, 28),
    displaySmall: role(SonoFonts.heading, 25),
    headlineLarge: role(SonoFonts.heading, 22),
    headlineMedium: role(SonoFonts.heading, 20),
    headlineSmall: role(SonoFonts.heading, 18),
    titleLarge: role(SonoFonts.heading, 16),
    titleMedium: role(SonoFonts.heading, 15),
    titleSmall: role(SonoFonts.heading, 14),
    bodyLarge: role(SonoFonts.primary, 15),
    bodyMedium: role(SonoFonts.primary, 14),
    bodySmall: role(SonoFonts.primary, 13),
    labelLarge: role(SonoFonts.primary, 12),
    labelMedium: role(SonoFonts.primary, 11),
    labelSmall: role(SonoFonts.primary, 10),
  );
}
