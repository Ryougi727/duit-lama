// lib/services/local_storage/app_prefs.dart
import 'package:hive/hive.dart';
import 'hive_boxes.dart';

class AppPrefs {
  static const String _seenOnboarding = 'seenOnboarding';

  static Future<void> setSeenOnboarding(bool v) async {
    final box = Hive.box(HiveBoxes.appPrefs);
    await box.put(_seenOnboarding, v);
  }

  static bool getSeenOnboarding() {
    final box = Hive.box(HiveBoxes.appPrefs);
    return box.get(_seenOnboarding, defaultValue: false) as bool;
  }
}