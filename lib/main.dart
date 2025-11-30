import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // Correct import for initializeDateFormatting

import 'common/themes/app_theme.dart';
import 'services/local_storage/hive_service.dart';
import 'features/onboarding/controller/onboarding_controller.dart';
import 'features/onboarding/presentation/onboarding_page.dart';
import 'features/transactions/controller/transaction_controller.dart';
import 'features/categories/controller/category_controller.dart';
import 'features/settings/controller/settings_controller.dart';
import 'app/presentation/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();

  // Initialize locale data
  await initializeDateFormatting();

  final onboarding = OnboardingController();
  await onboarding.loadStatus();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => onboarding),
        ChangeNotifierProvider(create: (_) => TransactionController()),
        ChangeNotifierProvider(create: (_) => CategoryController()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = context.watch<OnboardingController>();

    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: onboarding.isCompleted
          ? const AppShell()
          : const OnboardingPage(),
    );
  }
}