// lib/features/categories/controller/category_controller.dart
import 'package:flutter/material.dart';
import '../data/models/category_model.dart';
import '../data/repositories/category_repository.dart';

class CategoryController extends ChangeNotifier {
  final CategoryRepository repo = CategoryRepository();

  List<CategoryModel> _items = [];
  List<CategoryModel> get items => _items;

  bool isLoading = false;

  CategoryController() {
    load();
    // seed default categories if empty
    _seedIfEmpty();
  }

  void _setLoading(bool v) {
    isLoading = v;
    notifyListeners();
  }

  void load() {
    _items = repo.getAll();
    notifyListeners();
  }

  Future<void> refresh() async {
    load();
  }

  Future<void> add(CategoryModel c) async {
    _setLoading(true);
    await repo.add(c);
    load();
    _setLoading(false);
  }

  Future<void> updateAt(int index, CategoryModel c) async {
    _setLoading(true);
    await repo.updateAt(index, c);
    load();
    _setLoading(false);
  }

  Future<void> deleteAt(int index) async {
    _setLoading(true);
    await repo.deleteAt(index);
    load();
    _setLoading(false);
  }

  CategoryModel? getAt(int index) {
    if (index < 0 || index >= _items.length) return null;
    return _items[index];
  }

  // seeds a few sensible categories
  Future<void> _seedIfEmpty() async {
    final current = repo.getAll();
    if (current.isNotEmpty) {
      _items = current;
      notifyListeners();
      return;
    }

    final defaults = <CategoryModel>[
      CategoryModel(name: 'Salary', colorValue: Colors.green.value, iconCodePoint: Icons.attach_money.codePoint, isIncomeCategory: true),
      CategoryModel(name: 'Freelance', colorValue: Colors.teal.value, iconCodePoint: Icons.work.codePoint, isIncomeCategory: true),
      CategoryModel(name: 'Food', colorValue: Colors.orange.value, iconCodePoint: Icons.fastfood.codePoint, isIncomeCategory: false),
      CategoryModel(name: 'Transport', colorValue: Colors.blue.value, iconCodePoint: Icons.directions_car.codePoint, isIncomeCategory: false),
      CategoryModel(name: 'Shopping', colorValue: Colors.purple.value, iconCodePoint: Icons.shopping_bag.codePoint, isIncomeCategory: false),
      CategoryModel(name: 'Bills', colorValue: Colors.red.value, iconCodePoint: Icons.receipt_long.codePoint, isIncomeCategory: false),
    ];

    _setLoading(true);
    for (var c in defaults) {
      await repo.add(c);
    }
    load();
    _setLoading(false);
  }
}
