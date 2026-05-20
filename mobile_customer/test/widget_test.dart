import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_customer/main.dart';

void main() {
  testWidgets('PayByChance demo opens with confidence onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const PayByChanceDemoApp());

    expect(find.text('PayByChance'), findsOneWidget);
    expect(find.text('Know the rules before you pay.'), findsOneWidget);
    expect(find.text('18+ and regulated participation'), findsOneWidget);
  });

  testWidgets('demo can enter the main dashboard shell', (tester) async {
    await tester.pumpWidget(const PayByChanceDemoApp());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(
      find.text('Turn everyday payments into transparent chances.'),
      findsOneWidget,
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Tickets'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
  });
}
