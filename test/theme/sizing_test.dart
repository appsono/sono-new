import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sono/theme/sizing.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/theme/tokens.dart';

void main() {
  test('scale 1 keeps the current sizes', () {
    const s = SonoSizing();
    expect(s.playerHeight, SonoSizes.playerHeight);
    expect(s.headerHeight, SonoSizes.headerHeight);
    expect(s.navBarRadius, SonoSizes.navBarRadius);
    expect(s.borderWidth, SonoSizes.borderWidth);
    expect(s.shellBottomInset(0), SonoSizes.playerHeight * 2 + 22 + 16);
    expect(s.radius.r8, SonoSizes.borderRadiusSm);
    expect(s.radius.r12, SonoSizes.borderRadius);
    expect(s.radius.r16, SonoSizes.borderRadiusLg);
    expect(s.icon.i18, SonoSizes.iconSm);
    expect(s.icon.i24, SonoSizes.iconMd);
    expect(s.icon.i32, SonoSizes.iconLg);
  });

  test('every value follows the scale', () {
    const base = SonoSizing();
    const big = SonoSizing(scale: 1.5);
    expect(big.space.s8, base.space.s8 * 1.5);
    expect(big.radius.r12, base.radius.r12 * 1.5);
    expect(big.icon.i24, base.icon.i24 * 1.5);
    expect(big.playerHeight, base.playerHeight * 1.5);
    expect(big.shellBottomInset(0), base.shellBottomInset(0) * 1.5);
  });

  test('floating bars clear a three-button nav bar', () {
    const s = SonoSizing();
    expect(s.floatingBarBottom(0), 22);
    expect(s.floatingBarBottom(24), 22);
    expect(s.floatingBarBottom(48), 56);
    expect(s.shellBottomInset(48), 56 + SonoSizes.playerHeight * 2 + 16);
  });

  test('lerp moves the scale', () {
    const a = SonoSizing();
    const b = SonoSizing(scale: 2);
    expect(a.lerp(b, 0.5).scale, 1.5);
    expect(a.lerp(null, 0.5).scale, 1);
  });

  testWidgets('theme carries the sizing', (tester) async {
    late SonoSizing seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildSonoTheme(SonoColors.dark, scale: 1.25),
        home: Builder(
          builder: (context) {
            seen = context.sizing;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen.scale, 1.25);
  });
}
