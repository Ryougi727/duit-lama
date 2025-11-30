// lib/features/categories/data/repositories/category_repository.dart
import 'package:hive/hive.dart';
import '../../../../services/local_storage/hive_boxes.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Box<CategoryModel> _box = Hive.box<CategoryModel>(HiveBoxes.categories);

  Future<int> add(CategoryModel category) async {
    return await _box.add(category);
  }

  List<CategoryModel> getAll() {
    return _box.values.toList();
  }

  Future<void> updateAt(int index, CategoryModel category) async {
    await _box.putAt(index, category);
  }

  Future<void> deleteAt(int index) async {
    await _box.deleteAt(index);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  int get length => _box.length;
}
