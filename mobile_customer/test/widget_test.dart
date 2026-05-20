import 'package:flutter_test/flutter_test.dart';
import 'package:paybychance_customer/main.dart';

void main() {
  testWidgets('PayByChance opens with simple onboarding', (tester) async {
    await tester.pumpWidget(const PayByChanceApp());

    expect(find.text('PayByChance'), findsOneWidget);
    expect(find.text('See what you pay for.'), findsOneWidget);
    expect(find.text('For age 18+'), findsOneWidget);
  });

  testWidgets('app can enter the main dashboard shell', (tester) async {
    await tester.pumpWidget(const PayByChanceApp());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pay small. See the rules. Follow your result.'),
      findsOneWidget,
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Tickets'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
  });
}
