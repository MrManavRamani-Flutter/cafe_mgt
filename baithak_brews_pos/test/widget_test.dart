import 'package:flutter_test/flutter_test.dart';
import 'package:baithak_brews_pos/main.dart';

void main() {
  testWidgets('BaithakBrewsApp builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BaithakBrewsApp());
    expect(find.byType(BaithakBrewsApp), findsOneWidget);
  });
}
