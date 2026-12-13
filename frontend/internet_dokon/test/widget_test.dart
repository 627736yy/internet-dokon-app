import 'package:flutter_test/flutter_test.dart';
import 'package:internet_dokon/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const InternetDokonApp());
    expect(find.text('Onlayn do‘kon'), findsOneWidget);
  });
}
