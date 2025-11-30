import 'package:flutter/material.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/transactions/presentation/pages/transaction_list_page.dart';
import '../../features/transactions/presentation/pages/transaction_form_page.dart';

class AppRoutes {
  // Nama routes
  
  static const home = "/home";
  static const dashboard = "/dashboard";
  static const transactions = "/transactions";
  static const categories = "/categories";
  static const settings = "/settings";
  static const addTransaction = "/transactions/add";

  // Map daftar route
  static Map<String, WidgetBuilder> routes = {
    dashboard: (_) => const DashboardPage(),
    transactions: (_) => const TransactionListPage(),
    addTransaction: (_) => const TransactionFormPage(),
  };
}
