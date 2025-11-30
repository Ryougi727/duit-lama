import 'package:flutter/material.dart';
import '../../common/ui/glass/glass_background.dart';
import '../../common/ui/glass/glass_bottom_nav.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/transactions/presentation/pages/transaction_list_page.dart';
import '../../features/categories/presentation/pages/category_list_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final pages = const [
    DashboardPage(),
    TransactionListPage(),
    CategoryListPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: pages[_index],
        ),
        bottomNavigationBar: GlassBottomNav(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
