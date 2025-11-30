// lib/features/settings/controller/settings_controller.dart
import 'package:flutter/material.dart';
import '../../../services/local_storage/theme_storage.dart';
import '../data/repositories/settings_repository.dart';
import '../../transactions/data/models/transaction_model.dart';

class SettingsController extends ChangeNotifier {
  final SettingsRepository repo;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  SettingsController({SettingsRepository? repository})
      : repo = repository ?? SettingsRepository() {
    _isDarkMode = ThemeStorage.getTheme();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await ThemeStorage.setTheme(value);
    notifyListeners();
  }

  void toggleDarkMode() {
    setDarkMode(!isDarkMode);
  }

  Future<void> clearAll() async {
    await repo.clearAllData();
    notifyListeners();
  }

  Future<List<TransactionModel>> backup() async {
    return await repo.getAllTransactions();
  }

  Future<void> restore(List<TransactionModel> list) async {
    await repo.restore(list);
    notifyListeners();
  }
}
