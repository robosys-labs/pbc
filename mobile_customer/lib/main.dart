import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(const PayByChanceApp());
}

class PayByChanceApp extends StatelessWidget {
  const PayByChanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PayByChance',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: PbcColors.surface,
        colorScheme: ColorScheme.fromSeed(
          seedColor: PbcColors.purple,
          primary: PbcColors.purple,
          secondary: PbcColors.orange,
          tertiary: PbcColors.green,
          surface: PbcColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: PbcColors.surface,
          foregroundColor: PbcColors.ink,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: PbcColors.border),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white,
          selectedColor: PbcColors.lavender,
          side: const BorderSide(color: PbcColors.border),
          labelStyle: const TextStyle(
            color: PbcColors.ink,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      home: const AppGate(),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  AppStartStep _step = AppStartStep.onboarding;

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case AppStartStep.onboarding:
        return OnboardingScreen(
          onComplete: () => setState(() => _step = AppStartStep.signup),
        );
      case AppStartStep.signup:
        return SignUpScreen(
          onComplete: () => setState(() => _step = AppStartStep.recharge),
        );
      case AppStartStep.recharge:
        return FirstRechargeScreen(
          onComplete: () => setState(() => _step = AppStartStep.firstTicket),
        );
      case AppStartStep.firstTicket:
        return FirstTicketScreen(
          onComplete: () => setState(() => _step = AppStartStep.app),
        );
      case AppStartStep.app:
        return const AppShell();
    }
  }
}

enum AppStartStep { onboarding, signup, recharge, firstTicket, app }

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _hasShownTour = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasShownTour) {
      _hasShownTour = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showTourSheet();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onOpenCycle: _showPurchaseSheet,
        onScan: () => _selectTab(2),
        onExplore: () => _selectTab(1),
        onGuide: _showTourSheet,
      ),
      ExplorePage(onOpenCycle: _showPurchaseSheet),
      ScanPage(onOpenCycle: _showPurchaseSheet),
      const TicketsPage(),
      const WalletPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const _BrandMark(),
        actions: [
          IconButton(
            tooltip: 'App guide',
            icon: const Icon(Icons.tips_and_updates_rounded),
            onPressed: _showTourSheet,
          ),
          IconButton(
            tooltip: 'Notification inbox',
            icon: const _NotificationBell(),
            onPressed: _showNotifications,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              tooltip: 'Profile and account safety',
              style: IconButton.styleFrom(
                backgroundColor: PbcColors.lavender,
                foregroundColor: PbcColors.purple,
              ),
              icon: const Icon(Icons.person_rounded),
              onPressed: _showProfileSheet,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: pages[_selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        indicatorColor: PbcColors.lavender,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: 'Tickets',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showPurchaseSheet(Cycle cycle) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          PurchaseSheet(cycle: cycle, onViewTickets: () => _selectTab(3)),
    );
  }

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const NotificationCenterSheet(),
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const _SimpleSheet(
        title: 'Safety settings',
        icon: Icons.verified_user_rounded,
        children: [
          _SettingRow(
            icon: Icons.password_rounded,
            title: 'Transaction PIN',
            value: 'Enabled',
          ),
          _SettingRow(
            icon: Icons.shield_rounded,
            title: 'Responsible play reminder',
            value: 'NGN 5,000 weekly',
          ),
          _SettingRow(
            icon: Icons.campaign_rounded,
            title: 'Marketing messages',
            value: 'Off',
          ),
          _SettingRow(
            icon: Icons.support_agent_rounded,
            title: 'Priority support',
            value: 'WhatsApp + email',
          ),
        ],
      ),
    );
  }

  void _showTourSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _SimpleSheet(
        title: 'Quick guide',
        icon: Icons.tips_and_updates_rounded,
        children: [
          _TimelineRow(
            title: 'First time',
            body:
                'Sign up, add money, buy one ticket, then follow your result.',
            color: PbcColors.orange,
          ),
          _TimelineRow(
            title: 'Home',
            body: 'See open chances and recent winners.',
            color: PbcColors.purple,
          ),
          _TimelineRow(
            title: 'Find chances',
            body: 'Pick cash wins or shop wins before you pay.',
            color: PbcColors.orange,
          ),
          _TimelineRow(
            title: 'Scan',
            body: 'Scan a shop QR. We check the shop first.',
            color: PbcColors.green,
          ),
          _TimelineRow(
            title: 'Tickets',
            body: 'See your ticket, payment number, and result.',
            color: PbcColors.purple,
          ),
          _TimelineRow(
            title: 'Wallet',
            body: 'Add money, see wins, and withdraw.',
            color: PbcColors.green,
          ),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.notifications_rounded),
        Positioned(
          right: -1,
          top: -2,
          child: Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: PbcColors.orange,
              shape: BoxShape.circle,
              border: Border.all(color: PbcColors.surface, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class NotificationCenterSheet extends StatefulWidget {
  const NotificationCenterSheet({super.key});

  @override
  State<NotificationCenterSheet> createState() =>
      _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<NotificationCenterSheet> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final notifications = SampleData.notifications
        .where((item) => _filter == 'All' || item.category == _filter)
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: PbcColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              const _SheetHandle(),
              const SizedBox(height: 18),
              Row(
                children: [
                  const _IconBadge(
                    icon: Icons.notifications_active_rounded,
                    color: PbcColors.purple,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Text(
                          'Tickets, payments, wins, and reminders.',
                          style: TextStyle(color: PbcColors.muted),
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(label: '3 new', color: PbcColors.orange),
                ],
              ),
              const SizedBox(height: 16),
              const _NotificationStatusPanel(),
              const SizedBox(height: 16),
              _ExploreFilterGroup(
                title: 'Messages',
                children: [
                  for (final filter in const [
                    ('All', Icons.inbox_rounded),
                    ('Tickets', Icons.confirmation_number_rounded),
                    ('Wins', Icons.emoji_events_rounded),
                    ('Money', Icons.account_balance_wallet_rounded),
                    ('Promos', Icons.campaign_rounded),
                  ])
                    _ExploreFilterChip(
                      icon: filter.$2,
                      label: filter.$1,
                      selected: _filter == filter.$1,
                      onTap: () => setState(() => _filter = filter.$1),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final item in notifications) ...[
                NotificationCard(item: item),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              const _SectionHeader(title: 'Message controls'),
              const SizedBox(height: 10),
              const _NotificationPreferenceCard(),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationStatusPanel extends StatelessWidget {
  const _NotificationStatusPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PbcColors.border),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _SignalTile(
              icon: Icons.phone_android_rounded,
              label: 'Push',
              value: 'On',
              color: PbcColors.green,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _SignalTile(
              icon: Icons.sms_rounded,
              label: 'SMS',
              value: 'Backup',
              color: PbcColors.purple,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _SignalTile(
              icon: Icons.mark_email_read_rounded,
              label: 'Inbox',
              value: 'Saved',
              color: PbcColors.orange,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalTile extends StatelessWidget {
  const _SignalTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: PbcColors.muted, fontSize: 11),
          ),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.unread
              ? item.color.withValues(alpha: 0.4)
              : PbcColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBadge(icon: item.icon, color: item.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusPill(label: item.category, color: item.color),
                    const SizedBox(width: 8),
                    Text(
                      item.time,
                      style: const TextStyle(
                        color: PbcColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.body,
                  style: const TextStyle(color: PbcColors.muted, height: 1.35),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openNotificationAction(context),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: Text(item.actionLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openNotificationAction(BuildContext context) {
    if (item.category == 'Wins') {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (context) => WinClaimSheet(ticket: SampleData.winTicket),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => _SimpleSheet(
        title: item.title,
        icon: item.icon,
        children: [
          _TimelineRow(
            title: item.actionLabel,
            body: item.body,
            color: item.color,
          ),
          const _TimelineRow(
            title: 'Saved in app',
            body: 'Saved in Notifications.',
            color: PbcColors.purple,
          ),
        ],
      ),
    );
  }
}

class _NotificationPreferenceCard extends StatelessWidget {
  const _NotificationPreferenceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: const Column(
        children: [
          _SettingRow(
            icon: Icons.emoji_events_rounded,
            title: 'Win alerts',
            value: 'Push + SMS',
          ),
          _SettingRow(
            icon: Icons.receipt_long_rounded,
            title: 'Payment receipts',
            value: 'Always on',
          ),
          _SettingRow(
            icon: Icons.nights_stay_rounded,
            title: 'Quiet hours',
            value: '10pm-7am',
          ),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = SampleData.onboarding[_page];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _BrandMark(),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: const Text('Skip intro'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: SampleData.onboarding.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final page = SampleData.onboarding[index];
                    return _OnboardingPage(item: page);
                  },
                ),
              ),
              const SizedBox(height: 12),
              _TrustBanner(
                icon: item.trustIcon,
                title: item.trustTitle,
                body: item.trustBody,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  for (
                    var index = 0;
                    index < SampleData.onboarding.length;
                    index++
                  )
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 8,
                      width: index == _page ? 28 : 8,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        color: index == _page
                            ? PbcColors.purple
                            : PbcColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: PbcColors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                    ),
                    onPressed: () {
                      if (_page == SampleData.onboarding.length - 1) {
                        widget.onComplete();
                        return;
                      }

                      _controller.nextPage(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    icon: Icon(
                      _page == SampleData.onboarding.length - 1
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(
                      _page == SampleData.onboarding.length - 1
                          ? 'Start'
                          : 'Next',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.item});

  final OnboardingPageData item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: item.background,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _IconBadge(icon: item.icon, color: item.iconColor),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Center(
                        child: _FloatIn(
                          child: PbcIllustration(
                            item.illustration,
                            height: 190,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: PbcColors.ink,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.body,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: PbcColors.muted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    return _StartFlowShell(
      title: 'Create account',
      subtitle: 'Use your phone number. It is fast.',
      stepText: 'Step ${_step + 1} of 3',
      progress: (_step + 1) / 3,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: switch (_step) {
          0 => _SignupPhoneStep(onNext: () => setState(() => _step = 1)),
          1 => _SignupCodeStep(onNext: () => setState(() => _step = 2)),
          _ => _SignupDoneStep(onNext: widget.onComplete),
        },
      ),
    );
  }
}

class _SignupPhoneStep extends StatelessWidget {
  const _SignupPhoneStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('signup-phone'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BigFlowIcon(icon: Icons.phone_android_rounded),
          const SizedBox(height: 18),
          Text(
            'What is your phone number?',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'We send a short code to this number.',
            style: TextStyle(color: PbcColors.muted, height: 1.35),
          ),
          const SizedBox(height: 18),
          const _ReadOnlyField(label: 'Name', value: 'Amina Okafor'),
          const SizedBox(height: 12),
          const _ReadOnlyField(label: 'Phone', value: '0801 234 5678'),
          const SizedBox(height: 18),
          const _TrustBanner(
            icon: Icons.lock_rounded,
            title: 'Your number is safe',
            body: 'We use it to log you in and send ticket messages.',
          ),
          const SizedBox(height: 12),
          const _ConsentRow(
            icon: Icons.verified_user_rounded,
            title: 'I am 18 or older',
            body: 'This is required before using PayByChance.',
          ),
          const SizedBox(height: 10),
          const _ConsentRow(
            icon: Icons.description_rounded,
            title: 'Rules and privacy accepted',
            body: 'You can read them again in Settings.',
          ),
          const SizedBox(height: 12),
          const _TipCard(text: 'Tip: Use the phone number you always carry.'),
          const SizedBox(height: 20),
          _PrimaryFlowButton(
            label: 'Send code',
            icon: Icons.sms_rounded,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _SignupCodeStep extends StatelessWidget {
  const _SignupCodeStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('signup-code'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BigFlowIcon(icon: Icons.password_rounded),
          const SizedBox(height: 18),
          Text(
            'Enter your code',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'This proves the phone number is yours.',
            style: TextStyle(color: PbcColors.muted, height: 1.35),
          ),
          const SizedBox(height: 18),
          Row(
            children: const [
              _CodeBox(value: '4'),
              _CodeBox(value: '8'),
              _CodeBox(value: '2'),
              _CodeBox(value: '1'),
            ],
          ),
          const SizedBox(height: 18),
          const _TrustBanner(
            icon: Icons.verified_user_rounded,
            title: 'Code confirmed',
            body: 'Next, set your safety PIN.',
          ),
          const SizedBox(height: 12),
          const _TipCard(text: 'Tip: Do not share your code with anyone.'),
          const SizedBox(height: 20),
          _PrimaryFlowButton(
            label: 'Confirm code',
            icon: Icons.check_circle_rounded,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _SignupDoneStep extends StatelessWidget {
  const _SignupDoneStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('signup-done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BigFlowIcon(
            icon: Icons.verified_rounded,
            color: PbcColors.green,
          ),
          const SizedBox(height: 18),
          Text(
            'Account ready',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your PIN is on. Now add money to buy your first ticket.',
            style: TextStyle(color: PbcColors.muted, height: 1.35),
          ),
          const SizedBox(height: 18),
          const _TimelineRow(
            title: 'Phone ready',
            body: '0801 234 5678 is ready for tickets and messages.',
            color: PbcColors.green,
          ),
          const _TimelineRow(
            title: 'PIN set',
            body: 'Use your PIN to withdraw or spend wins.',
            color: PbcColors.purple,
          ),
          const _TipCard(text: 'Tip: Your PIN protects your money.'),
          const SizedBox(height: 20),
          _PrimaryFlowButton(
            label: 'Add money',
            icon: Icons.account_balance_wallet_rounded,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class FirstRechargeScreen extends StatefulWidget {
  const FirstRechargeScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<FirstRechargeScreen> createState() => _FirstRechargeScreenState();
}

class _FirstRechargeScreenState extends State<FirstRechargeScreen> {
  int _amount = 2000;
  bool _paid = false;

  @override
  Widget build(BuildContext context) {
    return _StartFlowShell(
      title: 'Add money',
      subtitle: 'Put money in your wallet before you buy.',
      stepText: 'First top up',
      progress: _paid ? 1 : 0.65,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BigFlowIcon(icon: Icons.account_balance_wallet_rounded),
            const SizedBox(height: 18),
            Text(
              _paid ? 'Money added' : 'Choose amount',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              _paid
                  ? 'Your wallet can now buy tickets.'
                  : 'Start small. You can add more later.',
              style: const TextStyle(color: PbcColors.muted, height: 1.35),
            ),
            const SizedBox(height: 18),
            _WalletBalancePanel(
              balance: _paid ? _amount : 0,
              note: _paid ? 'Ready to buy ticket' : 'Current wallet',
            ),
            const SizedBox(height: 18),
            if (!_paid)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final amount in const [1000, 2000, 5000, 10000])
                    ChoiceChip(
                      label: Text(formatNaira(amount)),
                      selected: _amount == amount,
                      onSelected: (_) => setState(() => _amount = amount),
                    ),
                ],
              )
            else
              _TrustBanner(
                icon: Icons.receipt_long_rounded,
                title: 'Receipt saved',
                body: 'Payment number PBC-TOP-2041 is in your money history.',
              ),
            const SizedBox(height: 18),
            const _TimelineRow(
              title: 'Card or bank transfer',
              body: 'Money appears after payment.',
              color: PbcColors.orange,
            ),
            const _TipCard(text: 'Tip: Add money first, then buy ticket.'),
            const SizedBox(height: 20),
            _PrimaryFlowButton(
              label: _paid ? 'Buy first ticket' : 'Add ${formatNaira(_amount)}',
              icon: _paid
                  ? Icons.confirmation_number_rounded
                  : Icons.lock_rounded,
              onPressed: () {
                if (_paid) {
                  widget.onComplete();
                  return;
                }
                setState(() => _paid = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class FirstTicketScreen extends StatefulWidget {
  const FirstTicketScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<FirstTicketScreen> createState() => _FirstTicketScreenState();
}

class _FirstTicketScreenState extends State<FirstTicketScreen> {
  int _quantity = 1;
  bool _bought = false;

  @override
  Widget build(BuildContext context) {
    final cycle = SampleData.cycles.first;
    final total = cycle.ticketPrice * _quantity;
    final walletBalance = 2000 - (_bought ? total : 0);

    return _StartFlowShell(
      title: 'Buy ticket',
      subtitle: 'Use wallet money to buy your first ticket.',
      stepText: 'First ticket',
      progress: _bought ? 1 : 0.82,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WalletBalancePanel(
              balance: walletBalance,
              note: _bought ? 'After buying ticket' : 'Wallet money',
            ),
            const SizedBox(height: 16),
            CycleCard(cycle: cycle, onTap: () {}),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _panelDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How many tickets?',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton.outlined(
                        onPressed: _quantity == 1 || _bought
                            ? null
                            : () => setState(() => _quantity--),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '$_quantity',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Total ${formatNaira(total)}',
                              style: const TextStyle(
                                color: PbcColors.green,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: _bought
                            ? null
                            : () => setState(() => _quantity++),
                        style: IconButton.styleFrom(
                          backgroundColor: PbcColors.purple,
                        ),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_bought) ...[
              const _TrustBanner(
                icon: Icons.check_circle_rounded,
                title: 'Ticket bought',
                body:
                    'Ticket PBC-2412 is now in Tickets. We will tell you when winner is picked.',
              ),
              const SizedBox(height: 12),
              const _TimelineRow(
                title: 'Paid from wallet',
                body: 'Wallet paid for this ticket.',
                color: PbcColors.green,
              ),
              const _TimelineRow(
                title: 'Ticket saved',
                body: 'You can see it again anytime in Tickets.',
                color: PbcColors.purple,
              ),
            ] else ...[
              const _TransparencyChecklist(),
              const SizedBox(height: 12),
              const _TrustBanner(
                icon: Icons.info_rounded,
                title: 'You may not win',
                body:
                    'Buy only what you can afford. Your ticket and result stay in the app.',
              ),
              const SizedBox(height: 12),
              const _TipCard(text: 'Tip: One ticket gives one chance.'),
            ],
            const SizedBox(height: 20),
            _PrimaryFlowButton(
              label: _bought ? 'Go to app' : 'Buy with wallet',
              icon: _bought ? Icons.home_rounded : Icons.wallet_rounded,
              onPressed: () {
                if (_bought) {
                  widget.onComplete();
                  return;
                }
                setState(() => _bought = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StartFlowShell extends StatelessWidget {
  const _StartFlowShell({
    required this.title,
    required this.subtitle,
    required this.stepText,
    required this.progress,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String stepText;
  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BrandMark(),
              const SizedBox(height: 22),
              Text(
                stepText,
                style: const TextStyle(
                  color: PbcColors.purple,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: progress,
                  backgroundColor: PbcColors.border,
                  valueColor: const AlwaysStoppedAnimation(PbcColors.purple),
                ),
              ),
              const SizedBox(height: 12),
              const _FirstUsePath(),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: PbcColors.muted, height: 1.35),
              ),
              const SizedBox(height: 20),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryFlowButton extends StatelessWidget {
  const _PrimaryFlowButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: PbcColors.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class _FirstUsePath extends StatelessWidget {
  const _FirstUsePath();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PbcColors.border),
      ),
      child: const Row(
        children: [
          _PathStep(number: '1', label: 'Sign up'),
          _PathLine(),
          _PathStep(number: '2', label: 'Add money'),
          _PathLine(),
          _PathStep(number: '3', label: 'Buy ticket'),
          _PathLine(),
          _PathStep(number: '4', label: 'See result'),
        ],
      ),
    );
  }
}

class _PathStep extends StatelessWidget {
  const _PathStep({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: PbcColors.lavender,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: PbcColors.purple,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _PathLine extends StatelessWidget {
  const _PathLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 2,
      margin: const EdgeInsets.only(bottom: 22),
      color: PbcColors.border,
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PbcColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates_rounded, color: PbcColors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: PbcColors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: PbcColors.green, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  color: PbcColors.muted,
                  fontSize: 12,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BigFlowIcon extends StatelessWidget {
  const _BigFlowIcon({required this.icon, this.color = PbcColors.purple});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Icon(icon, color: color, size: 42),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: PbcColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 62,
        margin: const EdgeInsets.only(right: 10),
        decoration: _panelDecoration(),
        alignment: Alignment.center,
        child: Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}

class _WalletBalancePanel extends StatelessWidget {
  const _WalletBalancePanel({required this.balance, required this.note});

  final int balance;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PbcColors.purple,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(note, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            formatNaira(balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpenCycle,
    required this.onScan,
    required this.onExplore,
    required this.onGuide,
  });

  final ValueChanged<Cycle> onOpenCycle;
  final VoidCallback onScan;
  final VoidCallback onExplore;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _HeroPanel(onScan: onScan, onExplore: onExplore),
        const SizedBox(height: 16),
        const _ConfidenceStrip(),
        const SizedBox(height: 12),
        _NewCustomerGuideCard(onGuide: onGuide),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                label: 'Active tickets',
                value: '14',
                detail: '3 open chances',
                icon: Icons.confirmation_number_rounded,
                color: PbcColors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                label: 'Wallet balance',
                value: 'NGN 18,400',
                detail: '2 rewards pending',
                icon: Icons.account_balance_wallet_rounded,
                color: PbcColors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Live chances',
          action: 'See all',
          onTap: onExplore,
        ),
        const SizedBox(height: 10),
        for (final cycle in SampleData.cycles.take(2)) ...[
          CycleCard(cycle: cycle, onTap: () => onOpenCycle(cycle)),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        const _SectionHeader(title: 'Recent winners'),
        const SizedBox(height: 10),
        for (final winner in SampleData.winners) WinnerTile(winner: winner),
      ],
    );
  }
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.onOpenCycle});

  final ValueChanged<Cycle> onOpenCycle;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

enum CycleSort { prize, ticketPrice, timeLeft }

class _FilterOption {
  const _FilterOption({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _ExplorePageState extends State<ExplorePage> {
  String _filter = 'All';
  String _need = 'Best picks';
  CycleSort _sort = CycleSort.timeLeft;

  static const _typeOptions = [
    _FilterOption(label: 'All', icon: Icons.grid_view_rounded),
    _FilterOption(label: 'Cash', icon: Icons.payments_rounded),
    _FilterOption(label: 'Shop', icon: Icons.storefront_rounded),
    _FilterOption(label: 'Promo', icon: Icons.campaign_rounded),
  ];

  static const _needOptions = [
    _FilterOption(label: 'Best picks', icon: Icons.auto_awesome_rounded),
    _FilterOption(label: 'Near me', icon: Icons.near_me_rounded),
    _FilterOption(label: 'Ending soon', icon: Icons.timer_rounded),
    _FilterOption(label: 'NGN 250 tickets', icon: Icons.savings_rounded),
    _FilterOption(label: 'Shop wins', icon: Icons.qr_code_2_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final cycles = SampleData.cycles.where((cycle) {
      final typeMatch = _filter == 'All' || cycle.type == _filter;
      final needMatch = switch (_need) {
        'Near me' => cycle.distanceKm <= 3.5,
        'Ending soon' => cycle.minutesLeft <= 90,
        'NGN 250 tickets' => cycle.ticketPrice <= 250,
        'Shop wins' => cycle.type == 'Shop',
        _ => true,
      };
      return typeMatch && needMatch;
    }).toList();
    cycles.sort((left, right) {
      return switch (_sort) {
        CycleSort.prize => right.prizeAmount.compareTo(left.prizeAmount),
        CycleSort.ticketPrice => left.ticketPrice.compareTo(right.ticketPrice),
        CycleSort.timeLeft => left.minutesLeft.compareTo(right.minutesLeft),
      };
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Find chances',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pick by prize, price, place, or time left.',
          style: TextStyle(color: PbcColors.muted, height: 1.35),
        ),
        const SizedBox(height: 14),
        _ExploreSummary(
          count: cycles.length,
          filterLabel: _filter == 'All' ? _need : '$_filter, $_need',
          sortLabel: switch (_sort) {
            CycleSort.prize => 'big prize first',
            CycleSort.ticketPrice => 'lowest ticket first',
            CycleSort.timeLeft => 'ending soon first',
          },
        ),
        const SizedBox(height: 14),
        _DecisionGuideStrip(onTap: _showDecisionGuide),
        const SizedBox(height: 16),
        _ExploreFilterGroup(
          title: 'Show me',
          children: [
            for (final option in _needOptions)
              _ExploreFilterChip(
                icon: option.icon,
                label: option.label,
                selected: _need == option.label,
                onTap: () => setState(() => _need = option.label),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _ExploreFilterGroup(
          title: 'Win type',
          children: [
            for (final option in _typeOptions)
              _ExploreFilterChip(
                icon: option.icon,
                label: option.label,
                selected: _filter == option.label,
                onTap: () => setState(() => _filter = option.label),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _ExploreFilterGroup(
          title: 'Sort by',
          children: [
            _ExploreFilterChip(
              icon: Icons.emoji_events_rounded,
              label: 'Prize',
              selected: _sort == CycleSort.prize,
              onTap: () => setState(() => _sort = CycleSort.prize),
            ),
            _ExploreFilterChip(
              icon: Icons.sell_rounded,
              label: 'Ticket price',
              selected: _sort == CycleSort.ticketPrice,
              onTap: () => setState(() => _sort = CycleSort.ticketPrice),
            ),
            _ExploreFilterChip(
              icon: Icons.schedule_rounded,
              label: 'Time left',
              selected: _sort == CycleSort.timeLeft,
              onTap: () => setState(() => _sort = CycleSort.timeLeft),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: cycles.isEmpty
              ? EmptyStateCard(
                  key: const ValueKey('explore-empty'),
                  illustration: IllustrationAssets.emptyTickets,
                  title: 'No match right now',
                  body: 'Clear filters to see every open chance.',
                  actionLabel: 'Clear filters',
                  onAction: () => setState(() {
                    _filter = 'All';
                    _need = 'Best picks';
                  }),
                )
              : Column(
                  key: ValueKey('$_filter-$_need-$_sort'),
                  children: [
                    for (final cycle in cycles) ...[
                      CycleCard(
                        cycle: cycle,
                        onTap: () => widget.onOpenCycle(cycle),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  void _showDecisionGuide() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const _SimpleSheet(
        title: 'Before you buy',
        icon: Icons.fact_check_rounded,
        children: [
          _TimelineRow(
            title: '1. Prize',
            body: 'What can I win?',
            color: PbcColors.green,
          ),
          _TimelineRow(
            title: '2. Ticket price',
            body: 'How much is one chance?',
            color: PbcColors.purple,
          ),
          _TimelineRow(
            title: '3. Time left',
            body: 'How long before the draw?',
            color: PbcColors.orange,
          ),
          _TimelineRow(
            title: '4. Wheel',
            body: 'Watch the lucky number stop.',
            color: PbcColors.teal,
          ),
        ],
      ),
    );
  }
}

class _ExploreSummary extends StatelessWidget {
  const _ExploreSummary({
    required this.count,
    required this.filterLabel,
    required this.sortLabel,
  });

  final int count;
  final String filterLabel;
  final String sortLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: PbcColors.purple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt_rounded, color: PbcColors.purple),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count open chances | $filterLabel | $sortLabel',
              style: const TextStyle(
                color: PbcColors.purple,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionGuideStrip extends StatelessWidget {
  const _DecisionGuideStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PbcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check_rounded, color: PbcColors.teal),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Check before you pay',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              TextButton(onPressed: onTap, child: const Text('How to choose')),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: _SmallDecisionTile(
                  label: 'Prize',
                  value: 'Win value',
                  color: PbcColors.green,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SmallDecisionTile(
                  label: 'Price',
                  value: 'Per ticket',
                  color: PbcColors.purple,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SmallDecisionTile(
                  label: 'Wheel',
                  value: 'Lucky stop',
                  color: PbcColors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallDecisionTile extends StatelessWidget {
  const _SmallDecisionTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ExploreFilterGroup extends StatelessWidget {
  const _ExploreFilterGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: PbcColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }
}

class _ExploreFilterChip extends StatelessWidget {
  const _ExploreFilterChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? PbcColors.purple : PbcColors.ink;
    final background = selected ? PbcColors.lavender : Colors.white;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? PbcColors.purple : PbcColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: foreground),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.onOpenCycle});

  final ValueChanged<Cycle> onOpenCycle;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _resolved = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Scan shop QR',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Check the shop before you buy.',
          style: TextStyle(color: PbcColors.muted, height: 1.35),
        ),
        const SizedBox(height: 18),
        _PulsingScanFrame(
          resolved: _resolved,
          onScan: () => setState(() => _resolved = true),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _resolved
              ? _MerchantResolvedCard(
                  cycle: SampleData.cycles.first,
                  onContinue: () => widget.onOpenCycle(SampleData.cycles.first),
                )
              : EmptyStateCard(
                  key: const ValueKey('scan-empty'),
                  illustration: IllustrationAssets.emptyNotifications,
                  title: 'Ready to scan',
                  body: 'Use a PayByChance QR at the shop.',
                  actionLabel: 'Scan sample QR',
                  onAction: () => setState(() => _resolved = true),
                ),
        ),
        const SizedBox(height: 16),
        const _ProcessStepper(),
      ],
    );
  }
}

class _PulsingScanFrame extends StatelessWidget {
  const _PulsingScanFrame({required this.resolved, required this.onScan});

  final bool resolved;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PbcColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: resolved ? 1 : 0),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: 1 + (value * 0.03),
                  child: Opacity(opacity: 0.82 + (value * 0.18), child: child),
                );
              },
              child: const PbcIllustration(
                IllustrationAssets.scanMerchant,
                height: 235,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: resolved ? PbcColors.green : PbcColors.orange,
                foregroundColor: Colors.white,
              ),
              onPressed: onScan,
              icon: Icon(
                resolved
                    ? Icons.verified_rounded
                    : Icons.qr_code_scanner_rounded,
              ),
              label: Text(resolved ? 'Shop checked' : 'Scan sample QR'),
            ),
          ),
        ],
      ),
    );
  }
}

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  String _segment = 'Active';

  @override
  Widget build(BuildContext context) {
    final tickets = switch (_segment) {
      'Active' =>
        SampleData.tickets
            .where(
              (ticket) => ticket.status == 'Live' || ticket.status == 'Pending',
            )
            .toList(),
      'History' =>
        SampleData.tickets
            .where((ticket) => ticket.status == 'Closed')
            .toList(),
      'Claims' =>
        SampleData.tickets.where((ticket) => ticket.status == 'Won').toList(),
      _ => <Ticket>[],
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Tickets',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tickets, payments, wins, and receipts.',
          style: TextStyle(color: PbcColors.muted, height: 1.35),
        ),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Active', label: Text('Active')),
            ButtonSegment(value: 'History', label: Text('History')),
            ButtonSegment(value: 'Claims', label: Text('Wins')),
          ],
          selected: {_segment},
          onSelectionChanged: (value) => setState(() => _segment = value.first),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: PbcColors.lavender,
            selectedForegroundColor: PbcColors.purple,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: tickets.isEmpty
              ? EmptyStateCard(
                  key: const ValueKey('tickets-empty'),
                  illustration: IllustrationAssets.emptyTickets,
                  title: 'No tickets here',
                  body: 'New tickets and wins show here.',
                  actionLabel: 'How wins work',
                  onAction: _showWinnerRules,
                )
              : Column(
                  key: ValueKey(_segment),
                  children: [
                    for (final ticket in tickets) ...[
                      TicketCard(
                        ticket: ticket,
                        onUseWin: ticket.status == 'Won'
                            ? () => _showWinFlow(ticket)
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  void _showWinnerRules() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const _SimpleSheet(
        title: 'How wins work',
        icon: Icons.emoji_events_rounded,
        children: [
          _TimelineRow(
            title: '1. We tell you',
            body: 'You get an app message and SMS.',
            color: PbcColors.orange,
          ),
          _TimelineRow(
            title: '2. Use before time',
            body: 'Some wins expire at the time shown in the app.',
            color: PbcColors.purple,
          ),
          _TimelineRow(
            title: '3. Get or spend it',
            body: 'Cash goes to wallet. Shop wins work at the shop.',
            color: PbcColors.green,
          ),
        ],
      ),
    );
  }

  void _showWinFlow(Ticket ticket) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WinClaimSheet(ticket: ticket),
    );
  }
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: PbcColors.purple,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Available wallet',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              const Text(
                'NGN 18,400.00',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _WalletAction(
                icon: Icons.add_card_rounded,
                label: 'Add money',
                onTap: () => _showAddMoneySheet(context),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _WalletAction(
                      icon: Icons.call_made_rounded,
                      label: 'Withdraw',
                      onTap: () => _showWalletSheet(
                        context,
                        title: 'Withdraw to bank',
                        icon: Icons.call_made_rounded,
                        children: const [
                          _TimelineRow(
                            title: 'Choose bank account',
                            body:
                                'Use a Nigerian bank account that has your name.',
                            color: PbcColors.purple,
                          ),
                          _TimelineRow(
                            title: 'Confirm with PIN',
                            body: 'Use your PIN to withdraw.',
                            color: PbcColors.orange,
                          ),
                          _TimelineRow(
                            title: 'Track payout',
                            body:
                                'We show the payout number in your money history.',
                            color: PbcColors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _WalletAction(
                      icon: Icons.storefront_rounded,
                      label: 'Use shop win',
                      onTap: () => _showWinSheet(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _TrustBanner(
          icon: Icons.receipt_long_rounded,
          title: 'Money history',
          body: 'Every money move is listed here.',
        ),
        const SizedBox(height: 18),
        const _SectionHeader(title: 'Money history'),
        const SizedBox(height: 10),
        for (final entry in SampleData.walletEntries)
          WalletEntryTile(entry: entry),
        const SizedBox(height: 8),
        const _SectionHeader(title: 'Withdraw help'),
        const SizedBox(height: 10),
        EmptyStateCard(
          illustration: IllustrationAssets.emptyWallet,
          title: 'Withdraw with your bank',
          body: 'Missing bank details show here.',
          actionLabel: 'How withdraw works',
          onAction: () => _showWalletSheet(
            context,
            title: 'How withdraw works',
            icon: Icons.policy_rounded,
            children: const [
              _TimelineRow(
                title: 'Use your own account',
                body: 'The bank name should match your PayByChance name.',
                color: PbcColors.purple,
              ),
              _TimelineRow(
                title: 'Money history',
                body: 'Every money move is listed.',
                color: PbcColors.green,
              ),
              _TimelineRow(
                title: 'Help is saved',
                body: 'If withdraw fails, we save a help number.',
                color: PbcColors.orange,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static void _showWalletSheet(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) =>
          _SimpleSheet(title: title, icon: icon, children: children),
    );
  }

  static void _showAddMoneySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const WalletTopUpSheet(),
    );
  }

  static void _showWinSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WinClaimSheet(ticket: SampleData.winTicket),
    );
  }
}

class WalletTopUpSheet extends StatefulWidget {
  const WalletTopUpSheet({super.key});

  @override
  State<WalletTopUpSheet> createState() => _WalletTopUpSheetState();
}

class _WalletTopUpSheetState extends State<WalletTopUpSheet> {
  int _amount = 2000;
  bool _paid = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _IconBadge(
                  icon: Icons.add_card_rounded,
                  color: PbcColors.purple,
                ),
                const SizedBox(width: 12),
                Text(
                  _paid ? 'Money added' : 'Add money',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _WalletBalancePanel(
              balance: _paid ? 18400 + _amount : 18400,
              note: _paid ? 'New wallet money' : 'Current wallet',
            ),
            const SizedBox(height: 16),
            if (!_paid)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final amount in const [1000, 2000, 5000, 10000])
                    ChoiceChip(
                      label: Text(formatNaira(amount)),
                      selected: _amount == amount,
                      onSelected: (_) => setState(() => _amount = amount),
                    ),
                ],
              )
            else
              const _TrustBanner(
                icon: Icons.receipt_long_rounded,
                title: 'Receipt saved',
                body: 'Your money is ready. Payment number PBC-TOP-7781.',
              ),
            const SizedBox(height: 16),
            _PrimaryFlowButton(
              label: _paid ? 'Done' : 'Add ${formatNaira(_amount)}',
              icon: _paid ? Icons.check_circle_rounded : Icons.lock_rounded,
              onPressed: () {
                if (_paid) {
                  Navigator.of(context).pop();
                  return;
                }
                setState(() => _paid = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseSheet extends StatelessWidget {
  const PurchaseSheet({
    super.key,
    required this.cycle,
    required this.onViewTickets,
  });

  final Cycle cycle;
  final VoidCallback onViewTickets;

  @override
  Widget build(BuildContext context) {
    var quantity = 1;
    var termsAccepted = true;
    String? reference;

    return StatefulBuilder(
      builder: (context, setState) {
        final total = quantity * cycle.ticketPrice;
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.9,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            builder: (context, controller) {
              return ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: PbcColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    cycle.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cycle.description,
                    style: const TextStyle(
                      color: PbcColors.muted,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _AmountPill(
                          label: 'Reward value',
                          value: cycle.prize,
                          color: PbcColors.green,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AmountPill(
                          label: 'Ticket price',
                          value: formatNaira(cycle.ticketPrice),
                          color: PbcColors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ProgressBlock(cycle: cycle),
                  const SizedBox(height: 12),
                  LuckyWheelPreview(cycle: cycle),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _panelDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose tickets',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            IconButton.outlined(
                              tooltip: 'Reduce tickets',
                              onPressed: quantity == 1
                                  ? null
                                  : () => setState(() => quantity--),
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Total ${formatNaira(total)}',
                                    style: const TextStyle(
                                      color: PbcColors.green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton.filled(
                              tooltip: 'Add ticket',
                              style: IconButton.styleFrom(
                                backgroundColor: PbcColors.purple,
                              ),
                              onPressed: () => setState(() => quantity++),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _TransparencyChecklist(),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: termsAccepted,
                    onChanged: (value) =>
                        setState(() => termsAccepted = value ?? false),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'I am 18+ and I know I may not win.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (reference != null) ...[
                    const SizedBox(height: 12),
                    _TrustBanner(
                      icon: Icons.verified_rounded,
                      title: 'Payment started',
                      body:
                          'Payment number $reference is saved. Ticket appears after payment.',
                    ),
                    const SizedBox(height: 12),
                    const _PaymentVerificationTimeline(),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: termsAccepted
                          ? PbcColors.orange
                          : PbcColors.border,
                      foregroundColor: termsAccepted
                          ? Colors.white
                          : PbcColors.muted,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: termsAccepted
                        ? () {
                            if (reference == null) {
                              setState(() {
                                reference =
                                    'PBC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                              });
                              return;
                            }

                            Navigator.of(context).pop();
                            onViewTickets();
                          }
                        : null,
                    icon: Icon(
                      reference == null
                          ? Icons.lock_rounded
                          : Icons.confirmation_number_rounded,
                    ),
                    label: Text(
                      reference == null ? 'Start payment' : 'View tickets',
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class CycleCard extends StatelessWidget {
  const CycleCard({super.key, required this.cycle, required this.onTap});

  final Cycle cycle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _panelDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconBadge(icon: cycle.icon, color: cycle.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cycle.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cycle.owner,
                        style: const TextStyle(
                          color: PbcColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cycle.merchantAddress,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PbcColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusPill(label: cycle.type, color: cycle.color),
              ],
            ),
            const SizedBox(height: 14),
            _CyclePrimaryMetrics(cycle: cycle),
            const SizedBox(height: 14),
            _ProgressBlock(cycle: cycle),
            const SizedBox(height: 12),
            _WheelMini(cycle: cycle),
          ],
        ),
      ),
    );
  }
}

class _WheelMini extends StatelessWidget {
  const _WheelMini({required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: PbcColors.teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.casino_rounded, color: PbcColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Lucky wheel: ${cycle.wheelTurns} turns, stop #${cycle.winningNumber}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PbcColors.teal,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LuckyWheelPreview extends StatelessWidget {
  const LuckyWheelPreview({super.key, required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PbcColors.teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbcColors.teal.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.casino_rounded, color: PbcColors.teal),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Lucky wheel',
                  style: TextStyle(
                    color: PbcColors.teal,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _StatusPill(
                label: '${cycle.wheelTurns} turns',
                color: PbcColors.teal,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              LuckyWheel(
                ticketCount: cycle.threshold,
                stopNumber: cycle.winningNumber,
                turns: cycle.wheelTurns,
                size: 118,
                spinKey: cycle.title.hashCode,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    _WheelStat(
                      label: 'Tickets',
                      value: '${cycle.threshold}',
                      color: PbcColors.purple,
                    ),
                    const SizedBox(height: 8),
                    _WheelStat(
                      label: 'Speed',
                      value: cycle.wheelSpeed,
                      color: PbcColors.orange,
                    ),
                    const SizedBox(height: 8),
                    _WheelStat(
                      label: 'Stops',
                      value: '#${cycle.winningNumber}',
                      color: PbcColors.green,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WheelStat extends StatelessWidget {
  const _WheelStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: PbcColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class LuckyWheel extends StatefulWidget {
  const LuckyWheel({
    super.key,
    required this.ticketCount,
    required this.stopNumber,
    required this.turns,
    required this.size,
    required this.spinKey,
  });

  final int ticketCount;
  final int stopNumber;
  final double turns;
  final double size;
  final int spinKey;

  @override
  State<LuckyWheel> createState() => _LuckyWheelState();
}

class _LuckyWheelState extends State<LuckyWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant LuckyWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spinKey != widget.spinKey ||
        oldWidget.turns != widget.turns ||
        oldWidget.stopNumber != widget.stopNumber) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const segmentCount = 12;
    final bucket = ((widget.stopNumber - 1) % segmentCount).clamp(
      0,
      segmentCount - 1,
    );
    final stopAngle = -(bucket / segmentCount) * math.pi * 2;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final curved = Curves.easeOutCubic.transform(_controller.value);
              final rotation =
                  (widget.turns * math.pi * 2 * curved) + (stopAngle * curved);
              return Transform.rotate(angle: rotation, child: child);
            },
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _LuckyWheelPainter(stopNumber: widget.stopNumber),
            ),
          ),
          Positioned(
            top: 0,
            child: CustomPaint(
              size: const Size(22, 18),
              painter: _WheelPointerPainter(),
            ),
          ),
          Container(
            width: widget.size * 0.36,
            height: widget.size * 0.36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: PbcColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Text(
              '#${widget.stopNumber}',
              style: TextStyle(
                color: PbcColors.ink,
                fontWeight: FontWeight.w900,
                fontSize: widget.size < 130 ? 14 : 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuckyWheelPainter extends CustomPainter {
  const _LuckyWheelPainter({required this.stopNumber});

  final int stopNumber;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const segmentCount = 12;
    final colors = [
      PbcColors.purple,
      PbcColors.orange,
      PbcColors.green,
      PbcColors.teal,
      const Color(0xFF9B5DE5),
      const Color(0xFFFFB703),
    ];

    for (var index = 0; index < segmentCount; index++) {
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = colors[index % colors.length].withValues(alpha: 0.9);
      final start = -math.pi / 2 + (index * math.pi * 2 / segmentCount);
      final sweep = math.pi * 2 / segmentCount;
      canvas.drawArc(rect, start, sweep, true, paint);
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _LuckyWheelPainter oldDelegate) {
    return oldDelegate.stopNumber != stopNumber;
  }
}

class _WheelPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = PbcColors.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CyclePrimaryMetrics extends StatelessWidget {
  const _CyclePrimaryMetrics({required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PbcColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prize',
                  style: TextStyle(color: PbcColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  cycle.prize,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: PbcColors.green,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CompactCycleMetric(
                icon: Icons.sell_rounded,
                label: 'Ticket',
                value: formatNaira(cycle.ticketPrice),
              ),
              const SizedBox(height: 8),
              _CompactCycleMetric(
                icon: Icons.schedule_rounded,
                label: 'Time',
                value: cycle.timeLeft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactCycleMetric extends StatelessWidget {
  const _CompactCycleMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: PbcColors.purple),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: PbcColors.muted, fontSize: 11),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}

class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket, this.onUseWin});

  final Ticket ticket;
  final VoidCallback? onUseWin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBadge(
                icon: Icons.confirmation_number_rounded,
                color: ticket.color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.cycle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      ticket.reference,
                      style: const TextStyle(color: PbcColors.muted),
                    ),
                  ],
                ),
              ),
              _StatusPill(label: ticket.status, color: ticket.color),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniFact(label: 'Tickets', value: '${ticket.quantity}'),
              _MiniFact(label: 'Paid', value: ticket.amount),
              _MiniFact(label: 'Winner', value: ticket.drawStatus),
            ],
          ),
          const SizedBox(height: 14),
          _TimelineRow(
            title: ticket.timelineTitle,
            body: ticket.timelineBody,
            color: ticket.color,
          ),
          if (ticket.status == 'Won') ...[
            const SizedBox(height: 12),
            _WinReadyPanel(ticket: ticket, onUseWin: onUseWin),
          ],
        ],
      ),
    );
  }
}

class _WinReadyPanel extends StatelessWidget {
  const _WinReadyPanel({required this.ticket, required this.onUseWin});

  final Ticket ticket;
  final VoidCallback? onUseWin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PbcColors.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: PbcColors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${ticket.prize ?? ticket.amount} ready to use',
                  style: const TextStyle(
                    color: PbcColors.green,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${ticket.merchantName ?? 'PayByChance'} - ${ticket.merchantAddress ?? 'Wallet'}',
            style: const TextStyle(color: PbcColors.muted, height: 1.3),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: PbcColors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: onUseWin,
            icon: const Icon(Icons.qr_code_2_rounded),
            label: const Text('Use win'),
          ),
        ],
      ),
    );
  }
}

class WinClaimSheet extends StatefulWidget {
  const WinClaimSheet({super.key, required this.ticket});

  final Ticket ticket;

  @override
  State<WinClaimSheet> createState() => _WinClaimSheetState();
}

class _WinClaimSheetState extends State<WinClaimSheet> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final steps = ['Wheel', 'Pass', 'Cashier', 'Receipt'];

    return Container(
      decoration: const BoxDecoration(
        color: PbcColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Stack(
        children: [
          DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.92,
            minChildSize: 0.6,
            maxChildSize: 0.96,
            builder: (context, controller) {
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                      children: [
                        const _SheetHandle(),
                        const SizedBox(height: 18),
                        _WinHero(ticket: ticket),
                        const SizedBox(height: 16),
                        _ClaimStepTabs(steps: steps, selected: _step),
                        const SizedBox(height: 16),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          child: switch (_step) {
                            0 => _WinWheelStep(ticket: ticket),
                            1 => _ShopPassStep(ticket: ticket),
                            2 => _ScanShopStep(ticket: ticket),
                            _ => _WinReceiptStep(ticket: ticket),
                          },
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    decoration: BoxDecoration(
                      color: PbcColors.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _step == steps.length - 1
                            ? PbcColors.green
                            : PbcColors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () {
                        if (_step == steps.length - 1) {
                          Navigator.of(context).pop();
                          return;
                        }
                        setState(() => _step++);
                      },
                      icon: Icon(
                        _step == steps.length - 1
                            ? Icons.check_circle_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _step == steps.length - 1
                            ? 'Done'
                            : switch (_step) {
                                0 => 'Open shop pass',
                                1 => 'Show QR to cashier',
                                _ => 'Save receipt',
                              },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (_step == 0) const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }
}

class _WinHero extends StatelessWidget {
  const _WinHero({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PbcColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconBadge(
                icon: Icons.emoji_events_rounded,
                color: PbcColors.orange,
              ),
              const Spacer(),
              _StatusPill(label: 'Winner', color: PbcColors.orange),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            ticket.prize ?? ticket.amount,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${ticket.cycle} - ${ticket.reference}',
            style: const TextStyle(color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _DarkMetric(
                  label: 'Use by',
                  value: ticket.claimDeadline ?? 'Today',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DarkMetric(
                  label: 'Branch',
                  value: ticket.merchantName ?? 'Wallet',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkMetric extends StatelessWidget {
  const _DarkMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClaimStepTabs extends StatelessWidget {
  const _ClaimStepTabs({required this.steps, required this.selected});

  final List<String> steps;
  final int selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < steps.length; index++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: index <= selected ? PbcColors.purple : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: index <= selected
                      ? PbcColors.purple
                      : PbcColors.border,
                ),
              ),
              child: Text(
                steps[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: index <= selected ? Colors.white : PbcColors.muted,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          if (index != steps.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _WinWheelStep extends StatefulWidget {
  const _WinWheelStep({required this.ticket});

  final Ticket ticket;

  @override
  State<_WinWheelStep> createState() => _WinWheelStepState();
}

class _WinWheelStepState extends State<_WinWheelStep> {
  int _spin = 0;

  static const _turns = [7.4, 8.1, 6.6, 9.2];
  static const _stops = [164, 73, 119, 28];
  static const _speeds = ['Fast', 'Faster', 'Steady', 'Very fast'];

  @override
  Widget build(BuildContext context) {
    final index = _spin % _turns.length;
    final turns = _spin == 0
        ? widget.ticket.wheelTurns ?? _turns[index]
        : _turns[index];
    final stopNumber = _spin == 0
        ? widget.ticket.winningNumber ?? _stops[index]
        : _stops[index];
    final speed = _spin == 0
        ? widget.ticket.wheelSpeed ?? _speeds[index]
        : _speeds[index];

    return Column(
      key: const ValueKey('wheel-step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Watch the wheel',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text(
          'Watch it spin. Speed and turns are shown.',
          style: TextStyle(color: PbcColors.muted, height: 1.35),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _panelDecoration(),
          child: Column(
            children: [
              LuckyWheel(
                ticketCount: 200,
                stopNumber: stopNumber,
                turns: turns,
                size: 210,
                spinKey: _spin,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _WheelStat(
                      label: 'Tickets',
                      value: '200',
                      color: PbcColors.purple,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WheelStat(
                      label: 'Turns',
                      value: turns.toStringAsFixed(1),
                      color: PbcColors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WheelStat(
                      label: 'Stops',
                      value: '#$stopNumber',
                      color: PbcColors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusPill(label: speed, color: PbcColors.teal),
                  const _StatusPill(label: '1 ticket', color: PbcColors.orange),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: PbcColors.purple,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => setState(() => _spin++),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Spin again with 1 ticket'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShopPassStep extends StatelessWidget {
  const _ShopPassStep({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('shop-pass-step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop win pass',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: PbcColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _IconBadge(
                    icon: Icons.storefront_rounded,
                    color: PbcColors.green,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.merchantName ?? 'Mattoris Supermarts',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          ticket.merchantAddress ?? 'Shop address',
                          style: const TextStyle(
                            color: PbcColors.muted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _WheelStat(
                      label: 'Shop credit',
                      value: ticket.prize ?? ticket.amount,
                      color: PbcColors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WheelStat(
                      label: 'Pass code',
                      value: ticket.claimCode ?? 'PBC-WIN-4810',
                      color: PbcColors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _WheelStat(
                label: 'Expires',
                value: ticket.claimDeadline ?? '26 May, 6:00 PM',
                color: PbcColors.orange,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanShopStep extends StatelessWidget {
  const _ScanShopStep({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('scan-shop-step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Show QR to cashier',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _panelDecoration(),
          child: Column(
            children: [
              Container(
                width: 150,
                height: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: PbcColors.ink,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  color: Colors.white,
                  size: 92,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _WheelStat(
                      label: 'Spend from',
                      value: 'Shop credit',
                      color: PbcColors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WheelStat(
                      label: 'Cash wallet',
                      value: 'Untouched',
                      color: PbcColors.purple,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _ShopScanSteps(),
      ],
    );
  }
}

class _ShopScanSteps extends StatelessWidget {
  const _ShopScanSteps();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: const Column(
        children: [
          _TimelineRow(
            title: '1. At the branch',
            body: 'Use the address on your shop pass.',
            color: PbcColors.green,
          ),
          _TimelineRow(
            title: '2. Cashier scans',
            body: 'The spend comes from shop credit.',
            color: PbcColors.purple,
          ),
          _TimelineRow(
            title: '3. Receipt saved',
            body: 'The same win cannot be used twice.',
            color: PbcColors.orange,
          ),
        ],
      ),
    );
  }
}

class _WinReceiptStep extends StatelessWidget {
  const _WinReceiptStep({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('receipt-step'),
      children: [
        const _TrustBanner(
          icon: Icons.receipt_long_rounded,
          title: 'Receipt saved',
          body:
              'The merchant spend is now in Wallet and the win cannot be used twice.',
        ),
        const SizedBox(height: 12),
        WalletEntryTile(
          entry: WalletEntry(
            title: 'Shop win used',
            reference:
                '${ticket.merchantName ?? 'Mattoris'} - receipt ${ticket.claimCode ?? 'PBC-WIN-4810'}',
            amount: '-${ticket.prize ?? ticket.amount}',
            icon: Icons.receipt_long_rounded,
            color: PbcColors.green,
          ),
        ),
      ],
    );
  }
}

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      PbcColors.orange,
      PbcColors.green,
      PbcColors.purple,
      PbcColors.teal,
    ];
    final center = Offset(size.width / 2, 120);
    for (var index = 0; index < 34; index++) {
      final angle = (index / 34) * math.pi * 2;
      final speed = 90 + (index % 5) * 24;
      final fall = progress * progress * 260;
      final offset = Offset(
        center.dx + math.cos(angle) * speed * progress,
        center.dy + math.sin(angle) * speed * progress + fall,
      );
      final paint = Paint()
        ..color = colors[index % colors.length].withValues(
          alpha: (1 - progress).clamp(0.0, 1.0),
        );
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(angle + progress * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, -7, 8, 14),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class WinnerTile extends StatelessWidget {
  const WinnerTile({super.key, required this.winner});

  final Winner winner;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          const _IconBadge(
            icon: Icons.emoji_events_rounded,
            color: PbcColors.orange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  winner.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${winner.cycle} - ${winner.time}',
                  style: const TextStyle(color: PbcColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            winner.amount,
            style: const TextStyle(
              color: PbcColors.green,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class WalletEntryTile extends StatelessWidget {
  const WalletEntryTile({super.key, required this.entry});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          _IconBadge(icon: entry.icon, color: entry.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  entry.reference,
                  style: const TextStyle(color: PbcColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            entry.amount,
            style: TextStyle(color: entry.color, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.illustration,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String illustration;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          PbcIllustration(illustration, height: 150),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: PbcColors.muted, height: 1.35),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class PbcIllustration extends StatelessWidget {
  const PbcIllustration(this.asset, {super.key, this.height});

  final String asset;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      semanticsLabel: 'PayByChance illustration',
    );
  }
}

class _FloatIn extends StatelessWidget {
  const _FloatIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
  }
}

class _PaymentVerificationTimeline extends StatelessWidget {
  const _PaymentVerificationTimeline();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          for (final item in const [
            ('Price saved', 'Your total is locked.'),
            ('Payment checked', 'Money received.'),
            ('Ticket shown', 'See it in Tickets.'),
          ])
            _VerificationStep(title: item.$1, body: item.$2),
        ],
      ),
    );
  }
}

class _VerificationStep extends StatelessWidget {
  const _VerificationStep({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.55, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: const Icon(
              Icons.radio_button_checked,
              color: PbcColors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  body,
                  style: const TextStyle(color: PbcColors.muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.onScan, required this.onExplore});

  final VoidCallback onScan;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PbcColors.lavender,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatusPill(label: 'Licensed', color: PbcColors.purple),
              const Spacer(),
              const Icon(Icons.verified_rounded, color: PbcColors.green),
            ],
          ),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerRight,
            child: _FloatIn(
              child: PbcIllustration(
                IllustrationAssets.heroPlatform,
                height: 150,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Pay small. See the rules. Follow your result.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.04,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Scan a shop QR, buy tickets, and see what happens next.',
            style: TextStyle(color: PbcColors.muted, height: 1.4),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: PbcColors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onScan,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('Scan QR'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PbcColors.purple,
                    side: const BorderSide(color: PbcColors.purple),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onExplore,
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Explore'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfidenceStrip extends StatelessWidget {
  const _ConfidenceStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbcColors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_rounded, color: PbcColors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Every order shows your payment number, ticket status, and help info.',
              style: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewCustomerGuideCard extends StatelessWidget {
  const _NewCustomerGuideCard({required this.onGuide});

  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PbcColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates_rounded, color: PbcColors.orange),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'New here? See the simple guide anytime.',
              style: TextStyle(fontWeight: FontWeight.w800, height: 1.3),
            ),
          ),
          TextButton(onPressed: onGuide, child: const Text('Guide')),
        ],
      ),
    );
  }
}

class _MerchantResolvedCard extends StatelessWidget {
  const _MerchantResolvedCard({required this.cycle, required this.onContinue});

  final Cycle cycle;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconBadge(
                icon: Icons.storefront_rounded,
                color: PbcColors.green,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cycle.owner,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      cycle.merchantAddress,
                      style: const TextStyle(
                        color: PbcColors.muted,
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusPill(label: 'Verified', color: PbcColors.green),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _AmountPill(
                  label: 'Reward',
                  value: cycle.prize,
                  color: PbcColors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AmountPill(
                  label: 'Ticket',
                  value: formatNaira(cycle.ticketPrice),
                  color: PbcColors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MerchantUsePanel(cycle: cycle),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: PbcColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onContinue,
            icon: const Icon(Icons.lock_rounded),
            label: const Text('Choose tickets'),
          ),
        ],
      ),
    );
  }
}

class _MerchantUsePanel extends StatelessWidget {
  const _MerchantUsePanel({required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PbcColors.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded, color: PbcColors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${cycle.distanceKm.toStringAsFixed(1)}km away - ${cycle.rewardUse}',
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessStepper extends StatelessWidget {
  const _ProcessStepper();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: const Column(
        children: [
          _TimelineRow(
            title: '1. Shop checked',
            body: 'Shop, prize, and price are shown.',
            color: PbcColors.green,
          ),
          _TimelineRow(
            title: '2. Pay safely',
            body: 'Ticket appears after payment.',
            color: PbcColors.orange,
          ),
          _TimelineRow(
            title: '3. See result',
            body: 'Open, closed, or won.',
            color: PbcColors.purple,
          ),
        ],
      ),
    );
  }
}

class _TransparencyChecklist extends StatelessWidget {
  const _TransparencyChecklist();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: const Column(
        children: [
          _CheckRow(text: 'Licensed service'),
          _CheckRow(text: 'Ticket appears after payment'),
          _CheckRow(text: 'Winner status is always shown'),
          _CheckRow(text: 'Support number saved'),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: PbcColors.green,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBlock extends StatelessWidget {
  const _ProgressBlock({required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${cycle.sold}/${cycle.threshold} tickets sold',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '${(cycle.progress * 100).round()}%',
              style: const TextStyle(
                color: PbcColors.purple,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: cycle.progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                minHeight: 9,
                value: value,
                backgroundColor: PbcColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(cycle.color),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.info_rounded, size: 16, color: PbcColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                cycle.strategy,
                style: const TextStyle(color: PbcColors.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBadge(icon: icon, color: color),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            detail,
            style: const TextStyle(color: PbcColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TrustBanner extends StatelessWidget {
  const _TrustBanner({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PbcColors.lavender.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PbcColors.purple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(color: PbcColors.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleSheet extends StatelessWidget {
  const _SimpleSheet({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconBadge(icon: icon, color: PbcColors.purple),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: PbcColors.border,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.body,
    required this.color,
  });

  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  body,
                  style: const TextStyle(color: PbcColors.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Icon(icon, color: PbcColors.purple),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: PbcColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onTap});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
      ],
    );
  }
}

class _AmountPill extends StatelessWidget {
  const _AmountPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: PbcColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _MiniFact extends StatelessWidget {
  const _MiniFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: PbcColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            IllustrationAssets.brandIcon,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'PayByChance',
          style: TextStyle(
            color: PbcColors.purple,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: PbcColors.border),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

String formatNaira(num amount) {
  final text = amount.toStringAsFixed(0);
  final chars = text.split('').reversed.toList();
  final parts = <String>[];

  for (var index = 0; index < chars.length; index++) {
    if (index != 0 && index % 3 == 0) {
      parts.add(',');
    }
    parts.add(chars[index]);
  }

  return 'NGN ${parts.reversed.join()}';
}

class PbcColors {
  static const lavender = Color(0xFFE9D9F8);
  static const purple = Color(0xFF6609B8);
  static const purpleSoft = Color(0xFF6F42C1);
  static const orange = Color(0xFFFF8A3D);
  static const green = Color(0xFF15803D);
  static const teal = Color(0xFF0F766E);
  static const ink = Color(0xFF1A1A1A);
  static const muted = Color(0xFF667085);
  static const border = Color(0xFFE5E7EB);
  static const surface = Color(0xFFF6F3FA);
}

class IllustrationAssets {
  static const brandIcon = 'assets/brand/paybychance_icon.svg';
  static const onboardingRules = 'assets/illustrations/onboarding_rules.svg';
  static const onboardingPayment =
      'assets/illustrations/onboarding_payment.svg';
  static const onboardingLive = 'assets/illustrations/onboarding_live.svg';
  static const onboardingWinner = 'assets/illustrations/onboarding_winner.svg';
  static const heroPlatform = 'assets/illustrations/hero_platform.svg';
  static const scanMerchant = 'assets/illustrations/scan_merchant.svg';
  static const emptyTickets = 'assets/illustrations/empty_tickets.svg';
  static const emptyWallet = 'assets/illustrations/empty_wallet.svg';
  static const emptyNotifications =
      'assets/illustrations/empty_notifications.svg';
}

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.body,
    required this.trustTitle,
    required this.trustBody,
    required this.icon,
    required this.trustIcon,
    required this.illustration,
    required this.background,
    required this.iconColor,
  });

  final String title;
  final String body;
  final String trustTitle;
  final String trustBody;
  final IconData icon;
  final IconData trustIcon;
  final String illustration;
  final Color background;
  final Color iconColor;
}

class Cycle {
  const Cycle({
    required this.title,
    required this.owner,
    required this.description,
    required this.prize,
    required this.prizeAmount,
    required this.ticketPrice,
    required this.minutesLeft,
    required this.distanceKm,
    required this.merchantAddress,
    required this.rewardUse,
    required this.wheelTurns,
    required this.wheelSpeed,
    required this.winningNumber,
    required this.sold,
    required this.threshold,
    required this.strategy,
    required this.type,
    required this.icon,
    required this.color,
  });

  final String title;
  final String owner;
  final String description;
  final String prize;
  final int prizeAmount;
  final int ticketPrice;
  final int minutesLeft;
  final double distanceKm;
  final String merchantAddress;
  final String rewardUse;
  final double wheelTurns;
  final String wheelSpeed;
  final int winningNumber;
  final int sold;
  final int threshold;
  final String strategy;
  final String type;
  final IconData icon;
  final Color color;

  double get progress => sold / threshold;

  String get timeLeft {
    if (minutesLeft < 60) {
      return '${minutesLeft}m left';
    }

    final hours = minutesLeft ~/ 60;
    final minutes = minutesLeft % 60;
    return minutes == 0 ? '${hours}h left' : '${hours}h ${minutes}m';
  }
}

class Ticket {
  const Ticket({
    required this.cycle,
    required this.reference,
    required this.status,
    required this.quantity,
    required this.amount,
    required this.drawStatus,
    required this.timelineTitle,
    required this.timelineBody,
    required this.color,
    this.prize,
    this.merchantName,
    this.merchantAddress,
    this.claimDeadline,
    this.claimCode,
    this.wheelTurns,
    this.wheelSpeed,
    this.winningNumber,
  });

  final String cycle;
  final String reference;
  final String status;
  final int quantity;
  final String amount;
  final String drawStatus;
  final String timelineTitle;
  final String timelineBody;
  final Color color;
  final String? prize;
  final String? merchantName;
  final String? merchantAddress;
  final String? claimDeadline;
  final String? claimCode;
  final double? wheelTurns;
  final String? wheelSpeed;
  final int? winningNumber;
}

class Winner {
  const Winner({
    required this.name,
    required this.cycle,
    required this.amount,
    required this.time,
  });

  final String name;
  final String cycle;
  final String amount;
  final String time;
}

class WalletEntry {
  const WalletEntry({
    required this.title,
    required this.reference,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String title;
  final String reference;
  final String amount;
  final IconData icon;
  final Color color;
}

class NotificationItem {
  const NotificationItem({
    required this.category,
    required this.title,
    required this.body,
    required this.time,
    required this.actionLabel,
    required this.icon,
    required this.color,
    this.unread = false,
  });

  final String category;
  final String title;
  final String body;
  final String time;
  final String actionLabel;
  final IconData icon;
  final Color color;
  final bool unread;
}

class SampleData {
  static const onboarding = [
    OnboardingPageData(
      title: 'Know the rules first.',
      body:
          'This app is for age 18+. See price, prize, and rules before you pay.',
      trustTitle: 'For age 18+',
      trustBody: 'You accept the rules and privacy before you start.',
      icon: Icons.rule_rounded,
      trustIcon: Icons.verified_user_rounded,
      illustration: IllustrationAssets.onboardingRules,
      background: PbcColors.lavender,
      iconColor: PbcColors.purple,
    ),
    OnboardingPageData(
      title: 'Sign up with your phone.',
      body: 'We send one short code. No long form.',
      trustTitle: 'Your account is yours',
      trustBody: 'The code helps keep your tickets safe.',
      icon: Icons.phone_android_rounded,
      trustIcon: Icons.sms_rounded,
      illustration: IllustrationAssets.onboardingPayment,
      background: Color(0xFFE7F7EC),
      iconColor: PbcColors.green,
    ),
    OnboardingPageData(
      title: 'Pay and see receipt.',
      body: 'Use wallet, card, or transfer. We show your payment number.',
      trustTitle: 'No card details saved',
      trustBody: 'Your ticket appears after payment.',
      icon: Icons.receipt_long_rounded,
      trustIcon: Icons.lock_rounded,
      illustration: IllustrationAssets.onboardingPayment,
      background: Color(0xFFE7F7EC),
      iconColor: PbcColors.green,
    ),
    OnboardingPageData(
      title: 'Follow your ticket.',
      body: 'See tickets sold, time left, and when a winner is picked.',
      trustTitle: 'Live updates',
      trustBody: 'Only paid tickets count.',
      icon: Icons.timeline_rounded,
      trustIcon: Icons.wifi_tethering_rounded,
      illustration: IllustrationAssets.onboardingLive,
      background: Color(0xFFFFEFE4),
      iconColor: PbcColors.orange,
    ),
    OnboardingPageData(
      title: 'Get win messages.',
      body: 'Turn on messages so we can tell you about tickets and wins.',
      trustTitle: 'You choose alerts',
      trustBody: 'Ticket, winner, and payment messages stay in the app.',
      icon: Icons.notifications_active_rounded,
      trustIcon: Icons.shield_rounded,
      illustration: IllustrationAssets.onboardingWinner,
      background: Color(0xFFF2EDFF),
      iconColor: PbcColors.purpleSoft,
    ),
  ];

  static const cycles = [
    Cycle(
      title: 'Lagos Grocery Boost',
      owner: 'Mattoris Supermarts',
      description: 'Win shop credit for everyday store purchases.',
      prize: 'NGN 10,000',
      prizeAmount: 10000,
      ticketPrice: 250,
      minutesLeft: 85,
      distanceKm: 1.8,
      merchantAddress: 'Plot 7, Admiralty Way, Lekki Phase 1, Lagos',
      rewardUse: 'Spend shop credit at this branch',
      wheelTurns: 7.4,
      wheelSpeed: 'Fast',
      winningNumber: 164,
      sold: 164,
      threshold: 200,
      strategy: 'Winner is picked when 200 paid tickets are sold.',
      type: 'Shop',
      icon: Icons.storefront_rounded,
      color: PbcColors.green,
    ),
    Cycle(
      title: 'Transfer Cash Friday',
      owner: 'PayByChance',
      description: 'Win cash that goes straight to your wallet.',
      prize: 'NGN 50,000',
      prizeAmount: 50000,
      ticketPrice: 250,
      minutesLeft: 240,
      distanceKm: 0.0,
      merchantAddress: 'Cash reward - paid to PayByChance wallet',
      rewardUse: 'Cash can be cashed out or spent',
      wheelTurns: 8.1,
      wheelSpeed: 'Faster',
      winningNumber: 429,
      sold: 429,
      threshold: 600,
      strategy: 'Winner is picked from paid tickets only.',
      type: 'Cash',
      icon: Icons.payments_rounded,
      color: PbcColors.purple,
    ),
    Cycle(
      title: 'Weekend Promo Run',
      owner: 'PayByChance Campaigns',
      description: 'Weekend chance with clear price, prize, and end time.',
      prize: 'NGN 25,000',
      prizeAmount: 25000,
      ticketPrice: 250,
      minutesLeft: 38,
      distanceKm: 4.2,
      merchantAddress: '7B Moshood Olugbani Street, Victoria Island, Lagos',
      rewardUse: 'Promo reward goes to wallet',
      wheelTurns: 6.6,
      wheelSpeed: 'Steady',
      winningNumber: 88,
      sold: 88,
      threshold: 120,
      strategy: 'We show how the winner is picked before you pay.',
      type: 'Promo',
      icon: Icons.campaign_rounded,
      color: PbcColors.orange,
    ),
  ];

  static const winners = [
    Winner(
      name: 'Ada*** 9021',
      cycle: 'Transfer Cash Friday',
      amount: 'NGN 50,000',
      time: '12 min ago',
    ),
    Winner(
      name: 'Tem*** 4810',
      cycle: 'Lagos Grocery Boost',
      amount: 'NGN 10,000',
      time: '1 hr ago',
    ),
  ];

  static const tickets = [
    Ticket(
      cycle: 'Lagos Grocery Boost',
      reference: 'PBC-2408-SQD',
      status: 'Live',
      quantity: 4,
      amount: 'NGN 1,000',
      drawStatus: '82%',
      timelineTitle: 'Tickets issued',
      timelineBody: 'Payment checked. Waiting for winner pick.',
      color: PbcColors.green,
    ),
    Ticket(
      cycle: 'Transfer Cash Friday',
      reference: 'PBC-2392-PAY',
      status: 'Pending',
      quantity: 2,
      amount: 'NGN 500',
      drawStatus: 'Check',
      timelineTitle: 'Waiting for payment',
      timelineBody: 'No double charge while we wait.',
      color: PbcColors.orange,
    ),
    Ticket(
      cycle: 'Weekend Promo Run',
      reference: 'PBC-2317-SQD',
      status: 'Closed',
      quantity: 8,
      amount: 'NGN 2,000',
      drawStatus: 'Closed',
      timelineTitle: 'Not selected',
      timelineBody: 'Receipt and result stay here.',
      color: PbcColors.purple,
    ),
    winTicket,
  ];

  static const winTicket = Ticket(
    cycle: 'Lagos Grocery Boost',
    reference: 'PBC-2298-WIN',
    status: 'Won',
    quantity: 4,
    amount: 'NGN 1,000',
    drawStatus: 'Won',
    timelineTitle: 'You won',
    timelineBody: 'Your shop credit is ready.',
    color: PbcColors.green,
    prize: 'NGN 10,000',
    merchantName: 'Mattoris Supermarts Osapa',
    merchantAddress: 'Plot 7, Admiralty Way, Lekki Phase 1, Lagos',
    claimDeadline: '26 May, 6:00 PM',
    claimCode: 'PBC-WIN-4810',
    wheelTurns: 7.4,
    wheelSpeed: 'Fast',
    winningNumber: 164,
  );

  static const walletEntries = [
    WalletEntry(
      title: 'Cash win added',
      reference: 'PBC-2298-WIN - win ready',
      amount: '+NGN 15,000',
      icon: Icons.add_card_rounded,
      color: PbcColors.green,
    ),
    WalletEntry(
      title: 'Shop win saved',
      reference: 'Mattoris Supermarts Osapa - expires in 89 days',
      amount: '+NGN 10,000',
      icon: Icons.store_mall_directory_rounded,
      color: PbcColors.purple,
    ),
    WalletEntry(
      title: 'Ticket purchase',
      reference: 'PBC-2408-SQD - paid',
      amount: '-NGN 1,000',
      icon: Icons.confirmation_number_rounded,
      color: PbcColors.orange,
    ),
  ];

  static const notifications = [
    NotificationItem(
      category: 'Wins',
      title: 'You won Lagos Grocery Boost',
      body: 'NGN 10,000 shop credit is ready.',
      time: 'Now',
      actionLabel: 'Use win',
      icon: Icons.emoji_events_rounded,
      color: PbcColors.green,
      unread: true,
    ),
    NotificationItem(
      category: 'Tickets',
      title: 'Ticket issued',
      body: 'Order PBC-2408 confirmed.',
      time: '5 min',
      actionLabel: 'See ticket',
      icon: Icons.confirmation_number_rounded,
      color: PbcColors.purple,
      unread: true,
    ),
    NotificationItem(
      category: 'Money',
      title: 'Payment received',
      body: 'Receipt PBC-TOP-2041 is saved.',
      time: '12 min',
      actionLabel: 'See receipt',
      icon: Icons.receipt_long_rounded,
      color: PbcColors.teal,
      unread: true,
    ),
    NotificationItem(
      category: 'Promos',
      title: 'Promo closes soon',
      body: 'Weekend Promo Run ends in 38 minutes.',
      time: '1 hr',
      actionLabel: 'See chance',
      icon: Icons.campaign_rounded,
      color: PbcColors.orange,
    ),
  ];
}
