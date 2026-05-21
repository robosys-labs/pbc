import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paybychance_customer/main.dart';

void main() {
  Future<void> tapVisible(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('PayByChance opens with simple onboarding', (tester) async {
    await tester.pumpWidget(const PayByChanceApp());

    expect(find.text('PayByChance'), findsOneWidget);
    expect(find.text('Know the rules first.'), findsOneWidget);
    expect(find.text('For age 18+'), findsOneWidget);
  });

  testWidgets('app shows sign up after onboarding', (tester) async {
    await tester.pumpWidget(const PayByChanceApp());

    await tester.tap(find.text('Skip intro'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Add money'), findsOneWidget);
    expect(find.text('Buy ticket'), findsWidgets);
    expect(find.text('I am 18 or older'), findsOneWidget);
    expect(find.text('Rules and privacy accepted'), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('explore filters show the main decision points', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ExplorePage(onOpenCycle: (_) {})),
      ),
    );

    expect(find.text('Show me'), findsOneWidget);
    expect(find.text('Win type'), findsOneWidget);
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.text('Near me'), findsOneWidget);
    expect(find.text('Ending soon'), findsOneWidget);
    expect(find.text('NGN 250 tickets'), findsOneWidget);
    expect(find.text('Shop wins'), findsOneWidget);
    expect(find.text('Prize'), findsWidgets);
    expect(find.text('Ticket price'), findsOneWidget);
    expect(find.text('Time left'), findsOneWidget);

    await tester.tap(find.text('Cash').first);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('1 open chances | Cash, Best picks'),
      findsOneWidget,
    );
    expect(find.text('Lagos Grocery Boost'), findsNothing);
  });

  testWidgets('notifications open win wheel and use flow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: NotificationCenterSheet())),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('You won Lagos Grocery Boost'), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('SMS'), findsOneWidget);

    await tester.tap(find.text('Use win').first);
    await tester.pumpAndSettle();

    expect(find.text('Watch the wheel'), findsOneWidget);
    expect(find.text('Turns'), findsOneWidget);
    expect(find.text('Stops'), findsOneWidget);
    expect(find.text('Spin again with 1 ticket'), findsOneWidget);

    await tapVisible(tester, 'Open shop pass');
    expect(find.text('Shop win pass'), findsOneWidget);
    expect(find.text('Pass code'), findsOneWidget);
    expect(
      find.text('Plot 7, Admiralty Way, Lekki Phase 1, Lagos'),
      findsOneWidget,
    );

    await tapVisible(tester, 'Show QR to cashier');
    expect(find.text('Spend from'), findsOneWidget);
    expect(find.text('Shop credit'), findsOneWidget);
    expect(find.text('Cash wallet'), findsOneWidget);
    expect(find.text('Untouched'), findsOneWidget);
  });

  testWidgets('first user can sign up, add money, buy ticket, and see guide', (
    tester,
  ) async {
    await tester.pumpWidget(const PayByChanceApp());

    await tester.tap(find.text('Skip intro'));
    await tester.pumpAndSettle();

    await tapVisible(tester, 'Send code');
    expect(find.text('Enter your code'), findsOneWidget);

    await tapVisible(tester, 'Confirm code');
    expect(find.text('Account ready'), findsOneWidget);

    await tapVisible(tester, 'Add money');
    expect(find.text('Choose amount'), findsOneWidget);

    await tapVisible(tester, 'Add NGN 2,000');
    expect(find.text('Money added'), findsOneWidget);

    await tapVisible(tester, 'Buy first ticket');
    expect(find.text('Buy ticket'), findsWidgets);

    await tapVisible(tester, 'Buy with wallet');
    expect(find.text('Ticket bought'), findsOneWidget);

    await tapVisible(tester, 'Go to app');

    expect(find.text('Quick guide'), findsOneWidget);
    expect(find.text('First time'), findsOneWidget);
    expect(
      find.text('Sign up, add money, buy one ticket, then follow your result.'),
      findsOneWidget,
    );
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Scan'), findsWidgets);
    expect(find.text('Tickets'), findsWidgets);
    expect(find.text('Wallet'), findsWidgets);
  });
}
