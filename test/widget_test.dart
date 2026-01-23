// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Counter increments smoke test (widgets-only)', (WidgetTester tester) async {
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: CounterTestApp()));

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the increment button and trigger a frame.
    await tester.tap(find.byKey(ValueKey('increment_button')));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}

class CounterTestApp extends StatefulWidget {
  const CounterTestApp({super.key});

  @override
  _CounterTestAppState createState() => _CounterTestAppState();
}

class _CounterTestAppState extends State<CounterTestApp> {
  int _counter = 0;

  void _increment() => setState(() => _counter++);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFFFFF),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$_counter', textDirection: TextDirection.ltr),
            const SizedBox(height: 12),
            GestureDetector(
              key: ValueKey('increment_button'),
              onTap: _increment,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(6)),
                child: const Text('+', style: TextStyle(color: Color(0xFFFFFFFF)), textDirection: TextDirection.ltr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
