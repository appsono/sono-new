import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sono/theme/breakpoints.dart';

void main() {
  test('classes by width', () {
    expect(windowClassForWidth(0), SonoWindowClass.compact);
    expect(windowClassForWidth(599.9), SonoWindowClass.compact);
    expect(windowClassForWidth(600), SonoWindowClass.medium);
    expect(windowClassForWidth(1023.9), SonoWindowClass.medium);
    expect(windowClassForWidth(1024), SonoWindowClass.expanded);
  });

  testWidgets('scope follows its own width, not the screen', (tester) async {
    final seen = <SonoWindowClass>[];
    Widget box(double width) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: width,
          child: SonoWindowScope(
            child: Builder(
              builder: (context) {
                seen.add(SonoWindow.of(context));
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );

    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(box(400));
    await tester.pumpWidget(box(800));
    await tester.pumpWidget(box(1200));
    expect(seen, [
      SonoWindowClass.compact,
      SonoWindowClass.medium,
      SonoWindowClass.expanded,
    ]);
  });

  testWidgets('dependents only rebuild when the class changes', (tester) async {
    var builds = 0;
    final counter = _Counter(onBuild: () => builds++);
    Widget box(double width) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: width,
          child: SonoWindowScope(child: counter),
        ),
      ),
    );

    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(box(700));
    await tester.pumpWidget(box(750));
    await tester.pumpWidget(box(800));
    expect(builds, 1);

    await tester.pumpWidget(box(1100));
    expect(builds, 2);
  });
}

class _Counter extends StatefulWidget {
  final VoidCallback onBuild;

  const _Counter({required this.onBuild});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) {
    SonoWindow.of(context);
    widget.onBuild();
    return const SizedBox();
  }
}
