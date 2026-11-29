import 'package:flutter_test/flutter_test.dart';
import 'package:sportshef/main.dart';

void main() {
  testWidgets('SportShef shows main navigation and workout action', (tester) async {
    await tester.pumpWidget(const SportShefApp());
    expect(find.text('SportShef'), findsOneWidget);
    expect(find.text('Начать тренировку'), findsOneWidget);
    await tester.tap(find.text('Начать тренировку'));
    await tester.pumpAndSettle();
    expect(find.text('Жим штанги лёжа'), findsOneWidget);
  });
}
