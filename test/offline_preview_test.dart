import 'package:daily_quotes_ai/main.dart';
import 'package:daily_quotes_ai/quotes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('offline quotes can be saved and removed locally',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: QuotesPage(online: false)));
    expect(find.text(localQuote('Motivation')), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    await tester.tap(find.text('Get daily quote'));
    await tester.pumpAndSettle();
    expect(find.text('Local fallback'), findsOneWidget);

    await tester.tap(find.text('Save favorite'));
    await tester.pumpAndSettle();
    expect(find.text(localQuote('Motivation')), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(find.text(localQuote('Motivation')), findsOneWidget);
  });
}
