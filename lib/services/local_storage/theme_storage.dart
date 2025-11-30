import 'package:hive/hive.dart';
import 'hive_boxes.dart';

class ThemeStorage {
  static const String key = 'isDarkMode';

  static Future<void> init() async {
    if (!Hive.isBoxOpen(HiveBoxes.theme)) {
      await Hive.openBox(HiveBoxes.theme);
    }
  }

  static bool getTheme() {
    final box = Hive.box(HiveBoxes.theme);
    return box.get(key, defaultValue: false);
  }

  static Future<void> setTheme(bool v) async {
    final box = Hive.box(HiveBoxes.theme);
    await box.put(key, v);
  }
}