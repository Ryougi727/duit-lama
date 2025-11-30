// lib/features/categories/data/models/category_model.dart
import 'package:hive/hive.dart';

class CategoryModel {
  String name;
  int colorValue; // Color value as int
  int iconCodePoint; // IconData.codePoint
  bool isIncomeCategory;

  CategoryModel({
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    required this.isIncomeCategory,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
        'isIncomeCategory': isIncomeCategory,
      };

  static CategoryModel fromMap(Map<String, dynamic> m) => CategoryModel(
        name: m['name'] as String,
        colorValue: m['colorValue'] as int,
        iconCodePoint: m['iconCodePoint'] as int,
        isIncomeCategory: m['isIncomeCategory'] as bool,
      );
}

// Manual Hive adapter (no build_runner required)
class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 1; // ensure unique (TransactionModel used 0)

  @override
  CategoryModel read(BinaryReader reader) {
    final name = reader.readString();
    final colorValue = reader.readInt();
    final iconCodePoint = reader.readInt();
    final isIncome = reader.readBool();
    return CategoryModel(
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      isIncomeCategory: isIncome,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer.writeString(obj.name);
    writer.writeInt(obj.colorValue);
    writer.writeInt(obj.iconCodePoint);
    writer.writeBool(obj.isIncomeCategory);
  }
}
