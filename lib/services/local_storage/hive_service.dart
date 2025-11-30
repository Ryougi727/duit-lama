// lib/services/local_storage/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/categories/data/models/category_model.dart';
import 'hive_boxes.dart';
import 'theme_storage.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters (ensure unique typeIds)
    Hive.registerAdapter(TransactionModelAdapter()); // typeId: 0
    Hive.registerAdapter(CategoryModelAdapter()); // typeId: 1

    // Open boxes if not already open
    if (!Hive.isBoxOpen(HiveBoxes.transactions)) {
      await Hive.openBox<TransactionModel>(HiveBoxes.transactions);
    }

    if (!Hive.isBoxOpen(HiveBoxes.categories)) {
      await Hive.openBox<CategoryModel>(HiveBoxes.categories);
    }

    // appPrefs box (simple key/value store)
    if (!Hive.isBoxOpen(HiveBoxes.appPrefs)) {
      await Hive.openBox(HiveBoxes.appPrefs);
    }

    // Theme storage
    await ThemeStorage.init();
  }

  // Onboarding status
  static bool getOnboardingCompleted() {
    try {
      final box = Hive.box(HiveBoxes.appPrefs);
      return box.get('onboardingCompleted', defaultValue: false) as bool;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setOnboardingCompleted(bool value) async {
    try {
      final box = Hive.box(HiveBoxes.appPrefs);
      await box.put('onboardingCompleted', value);
    } catch (_) {
      // Silent fail
    }
  }
}
