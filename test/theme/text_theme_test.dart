import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/theme/tokens.dart';

List<TextStyle> _roles(TextTheme t) => [
  t.displayLarge!,
  t.displayMedium!,
  t.displaySmall!,
  t.headlineLarge!,
  t.headlineMedium!,
  t.headlineSmall!,
  t.titleLarge!,
  t.titleMedium!,
  t.titleSmall!,
  t.bodyLarge!,
  t.bodyMedium!,
  t.bodySmall!,
  t.labelLarge!,
  t.labelMedium!,
  t.labelSmall!,
];

void main() {
  test('scale 1 keeps the snapped sizes', () {
    final roles = _roles(buildSonoTheme(SonoColors.dark).textTheme);
    expect(roles.map((s) => s.fontSize), [
      38,
      28,
      25,
      22,
      20,
      18,
      16,
      15,
      14,
      15,
      14,
      13,
      12,
      11,
      10,
    ]);
  });

  test('every role follows the scale', () {
    final base = _roles(buildSonoTheme(SonoColors.dark).textTheme);
    final big = _roles(buildSonoTheme(SonoColors.dark, scale: 1.3).textTheme);
    for (var i = 0; i < base.length; i++) {
      expect(big[i].fontSize, closeTo(base[i].fontSize! * 1.3, 1e-9));
    }
  });

  test('display, headling and title roles use the heading font', () {
    final roles = _roles(buildSonoTheme(SonoColors.dark).textTheme);
    expect(
      roles.take(9).map((s) => s.fontFamily),
      everyElement(SonoFonts.heading),
    );
    expect(
      roles.skip(9).map((s) => s.fontFamily),
      everyElement(SonoFonts.primary),
    );
  });
}
