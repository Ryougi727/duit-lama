// lib/features/categories/presentation/pages/category_form_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_dialog.dart';
import '../../../../common/ui/glass/glass_container.dart';
import '../../../../common/utils/validators.dart';
import '../../controller/category_controller.dart';
import '../../data/models/category_model.dart';

class CategoryFormPage extends StatefulWidget {
  final CategoryModel? category;

  const CategoryFormPage({super.key}) : category = null;

  const CategoryFormPage.edit(this.category, {super.key});

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameC;
  late TextEditingController _descC;

  late int _selectedColor;
  late IconData _selectedIcon;

  bool get isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();

    final c = widget.category;

    _nameC = TextEditingController(text: c?.name ?? "");
    _descC = TextEditingController();

    _selectedColor = c?.colorValue ?? 0xFF2196F3; // blueAccent color as int
    _selectedIcon = c != null
        ? IconData(c.iconCodePoint, fontFamily: 'MaterialIcons')
        : Icons.category_rounded;
  }

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final data = CategoryModel(
      name: _nameC.text.trim(),
      colorValue: _selectedColor,
      iconCodePoint: _selectedIcon.codePoint,
      isIncomeCategory: false, // default to expense, can be made configurable
    );

    try {
      if (isEdit) {
        final index = context.read<CategoryController>().items.indexWhere((c) => c.name == widget.category?.name);
        if (index >= 0) {
          await context.read<CategoryController>().updateAt(index, data);
          if (!mounted) return;
          await GlassDialog.success(context, message: 'Kategori diperbarui');
        }
      } else {
        await context.read<CategoryController>().add(data);
        if (!mounted) return;
        await GlassDialog.success(context, message: 'Kategori ditambahkan');
      }

      if (!mounted) return;
      Navigator.pop(context); // kembali ke list
    } catch (e) {
      if (!mounted) return;
      await GlassDialog.error(
        context,
        message: 'Gagal menyimpan kategori: ${e.toString()}',
        onRetry: _save,
      );
    }
  }

  Future<void> _pickColor() async {
    final result = await GlassDialog.showSheet<Color>(
      context,
      builder: (ctx) {
        final colors = [
          Colors.blueAccent,
          Colors.greenAccent,
          Colors.orangeAccent,
          Colors.purpleAccent,
          Colors.redAccent,
          Colors.tealAccent,
        ];

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Pilih Warna", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in colors)
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx, c),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  )
              ],
            ),
          ],
        );
      },
    );

    if (result != null) {
      setState(() => _selectedColor = result.value);
    }
  }

  Future<void> _pickIcon() async {
    final icons = [
      Icons.shopping_bag,
      Icons.fastfood,
      Icons.directions_car,
      Icons.home_rounded,
      Icons.savings,
      Icons.pets,
      Icons.card_giftcard,
      Icons.sports_esports,
    ];

    final result = await GlassDialog.showSheet<IconData>(
      context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Pilih Ikon", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                for (final ic in icons)
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx, ic),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(ic, color: Colors.white, size: 28),
                    ),
                  )
              ],
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );

    if (result != null) {
      setState(() => _selectedIcon = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_selectedColor);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: isEdit ? "Edit Kategori" : "Tambah Kategori",
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: GlassContainer(
            borderColor: Colors.white.withOpacity(0.2),
            borderRadius: 16, // Added borderRadius
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // ICON PICKER
                  GestureDetector(
                    onTap: _pickIcon,
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: color.withOpacity(0.15),
                      child: Icon(_selectedIcon, color: color, size: 42),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // COLOR PICKER BUTTON
                  TextButton(
                    onPressed: _pickColor,
                    child: Text(
                      "Pilih Warna",
                      style: TextStyle(color: color, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // NAME FIELD
                  TextFormField(
                    controller: _nameC,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Nama Kategori",
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                    validator: Validators.notEmpty,
                  ),
                  const SizedBox(height: 14),

                  // DESC FIELD
                  TextFormField(
                    controller: _descC,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Deskripsi (opsional)",
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _save,
                      child: Text(
                        isEdit ? "Simpan Perubahan" : "Tambah Kategori",
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}