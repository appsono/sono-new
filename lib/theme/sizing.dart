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

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

extension SonoSizingContext on BuildContext {
  SonoSizing get sizing => Theme.of(this).extension<SonoSizing>()!;

  double get floatingBarBottom =>
      sizing.floatingBarBottom(MediaQuery.viewPaddingOf(this).bottom);
  double get shellBottomInset =>
      sizing.shellBottomInset(MediaQuery.viewPaddingOf(this).bottom);
}

class SonoSizing extends ThemeExtension<SonoSizing> {
  final double scale;
  const SonoSizing({this.scale = 1});

  SonoSpace get space => SonoSpace(scale);
  SonoRadii get radius => SonoRadii(scale);
  SonoIconSizes get icon => SonoIconSizes(scale);

  double get headerHeight => 64 * scale;
  double get playerHeight => 70 * scale;
  double get navBarRadius => 30 * scale;
  double get borderWidth => 1.5 * scale;
  double get navItemWidth => 64 * scale;

  double floatingBarBottom(double systemNav) {
    final hasButtonNav = systemNav > 40;
    return hasButtonNav ? systemNav + space.s8 : 22 * scale;
  }

  double shellBottomInset(double systemNav) =>
      floatingBarBottom(systemNav) + playerHeight * 2 + space.s16;

  @override
  SonoSizing copyWith({double? scale}) =>
      SonoSizing(scale: scale ?? this.scale);

  @override
  SonoSizing lerp(SonoSizing? other, double t) {
    if (other == null) return this;
    return SonoSizing(scale: lerpDouble(scale, other.scale, t)!);
  }
}

class SonoSpace {
  final double _scale;
  const SonoSpace(this._scale);

  double get s2 => 2 * _scale;
  double get s4 => 4 * _scale;
  double get s6 => 6 * _scale;
  double get s8 => 8 * _scale;
  double get s10 => 10 * _scale;
  double get s12 => 12 * _scale;
  double get s14 => 14 * _scale;
  double get s16 => 16 * _scale;
  double get s20 => 20 * _scale;
  double get s24 => 24 * _scale;
  double get s32 => 32 * _scale;
}

class SonoRadii {
  final double _scale;
  const SonoRadii(this._scale);

  double get r4 => 4 * _scale;
  double get r8 => 8 * _scale;
  double get r12 => 12 * _scale;
  double get r16 => 16 * _scale;
  double get r20 => 20 * _scale;
  double get r24 => 24 * _scale;
}

class SonoIconSizes {
  final double _scale;
  const SonoIconSizes(this._scale);

  double get i16 => 16 * _scale;
  double get i18 => 18 * _scale;
  double get i20 => 20 * _scale;
  double get i24 => 24 * _scale;
  double get i32 => 32 * _scale;
}
