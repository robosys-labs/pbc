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
    expect(find.text('See what you pay for.'), findsOneWidget);
    expect(find.text('For age 18+'), findsOneWidget);
  });

  testWidgets('app shows sign up after onboarding', (tester) async {
    await tester.pumpWidget(const PayByChanceApp());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Add money'), findsOneWidget);
    expect(find.text('Buy ticket'), findsWidgets);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('first user can sign up, add money, buy ticket, and see guide', (
    tester,
  ) async {
    await tester.pumpWidget(const PayByChanceApp());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tapVisible(tester, 'Send code');
    expect(find.text('Enter your code'), findsOneWidget);

    await tapVisible(tester, 'Check code');
    expect(find.text('Account ready'), findsOneWidget);

    await tapVisible(tester, 'Add money');
    expect(find.text('Choose amount'), findsOneWidget);

    await tapVisible(tester, 'Add NGN 2,000');
    expect(find.text('Money added'), findsOneWidget);

    await tapVisible(tester, 'Buy first ticket');
    expect(find.text('Buy ticket'), findsWidgets);

    await tapVisible(tester, 'Pay from wallet');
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
