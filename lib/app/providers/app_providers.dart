// lib/app/providers/app_providers.dart
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/settings/controller/settings_controller.dart';
import '../../features/transactions/controller/transaction_controller.dart';
import '../../features/dashboard/controller/dashboard_controller.dart';
import '../../features/categories/controller/category_controller.dart';

List<SingleChildWidget> appProviders = [
  ChangeNotifierProvider(create: (_) => SettingsController()),
  ChangeNotifierProvider(create: (_) => CategoryController()),
  ChangeNotifierProvider(create: (_) => TransactionController()),

  ChangeNotifierProxyProvider<TransactionController, DashboardController>(
    create: (_) => DashboardController(TransactionController()),
    update: (_, t, __) => DashboardController(t),
  ),
];