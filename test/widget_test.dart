import 'package:flutter_test/flutter_test.dart';
import 'package:content_parser/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ContentParserApp());
    expect(find.text('Content Parser'), findsOneWidget);
  });
}
