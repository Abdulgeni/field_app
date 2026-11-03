import 'package:field_app/core/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpringCurve', () {
    test(
      'starts at 0, ends at 1 and is almost settled just before the end',
      () {
        final SpringCurve curve = SpringCurve();
        expect(curve.transform(0), 0);
        expect(curve.transform(1), 1);
        expect(curve.transform(0.99), closeTo(1, 0.02));
      },
    );

    test('overshoots a little, but never more than 15 percent', () {
      final SpringCurve curve = SpringCurve();
      double peak = 0;
      for (int i = 0; i <= 100; i++) {
        final double value = curve.transform(i / 100);
        if (value > peak) peak = value;
      }
      expect(peak, greaterThan(1.0));
      expect(peak, lessThanOrEqualTo(1.15));
    });

    test('rises at the start', () {
      final SpringCurve curve = SpringCurve();
      expect(curve.transform(0.05), greaterThan(0));
      expect(curve.transform(0.1), greaterThan(curve.transform(0.05)));
      expect(curve.transform(0.2), greaterThan(curve.transform(0.1)));
    });
  });

  group('SpringIn', () {
    double opacityOf(WidgetTester tester) {
      return tester
          .widget<Opacity>(
            find.descendant(
              of: find.byType(SpringIn),
              matching: find.byType(Opacity),
            ),
          )
          .opacity;
    }

    Widget host(Widget child, {bool reduce = false}) {
      return MaterialApp(
        home: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );
    }

    testWidgets('starts invisible and settles fully visible', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(const SpringIn(child: Text('hello'))));
      expect(opacityOf(tester), 0);
      await tester.pumpAndSettle();
      expect(opacityOf(tester), 1);
      expect(find.text('hello'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('with reduced motion the child is shown at once and nothing '
        'animates', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(const SpringIn(child: Text('hello')), reduce: true),
      );
      expect(opacityOf(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a delay holds the child back before the spring starts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SpringIn(
            delay: Duration(milliseconds: 200),
            child: Text('hello'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacityOf(tester), 0);
      await tester.pumpAndSettle();
      expect(opacityOf(tester), 1);
    });
  });
}
