import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snow_rush/main.dart';

void main() {
  testWidgets('Snow Rush app displays the game', (WidgetTester tester) async {
    await tester.pumpWidget(const SnowRushApp());
    expect(find.byWidgetPredicate((widget) => widget is GameWidget), findsOneWidget);
  });
}
