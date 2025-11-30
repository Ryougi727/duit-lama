import 'package:hive/hive.dart';

class StorageHelper {
  // ADD item
  static Future<void> add<T>(String boxName, T data) async {
    final box = Hive.box<T>(boxName);
    await box.add(data);
  }

  // GET all
  static List<T> getAll<T>(String boxName) {
    final box = Hive.box<T>(boxName);
    return box.values.toList();
  }

  // DELETE by index
  static Future<void> deleteAt<T>(String boxName, int index) async {
    final box = Hive.box<T>(boxName);
    await box.deleteAt(index);
  }

  // UPDATE by index
  static Future<void> updateAt<T>(String boxName, int index, T data) async {
    final box = Hive.box<T>(boxName);
    await box.putAt(index, data);
  }

  // CHECK if empty
  static bool isEmpty(String boxName) {
    final box = Hive.box(boxName);
    return box.isEmpty;
  }
}
