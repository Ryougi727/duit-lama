// lib/features/categories/presentation/pages/category_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../categories/controller/category_controller.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/pages/category_form_page.dart';
import '../../../../common/animations/nav.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      context.read<CategoryController>().load();
    } catch (e) {
      _error = "Gagal memuat kategori. ${e.toString()}";
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addCategory() {
    Nav.push(context, const CategoryFormPage());
  }

  @override
  Widget build(BuildContext context) {
    final catCtrl = context.watch<CategoryController>();

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Kategori"),
        floatingActionButton: FloatingActionButton(
          onPressed: _addCategory,
          child: const Icon(Icons.add),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? ErrorState(message: _error!, onRetry: _loadCategories)
                  : _buildContent(catCtrl),
        ),
      ),
    );
  }

  Widget _buildContent(CategoryController catCtrl) {
    final List<CategoryModel> items = catCtrl.items;

    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.category_rounded,
        title: "Belum ada kategori",
        description: "Buat kategori agar kamu bisa mengelompokkan transaksi.",
        buttonText: "Tambah Kategori",
        onButtonPressed: _addCategory,
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final c = items[idx];
        return GlassCard(
          borderColor: Colors.white.withOpacity(0.2),
          borderRadius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(c.colorValue).withValues(alpha: 0.12),
              child: Icon(IconData(c.iconCodePoint, fontFamily: 'MaterialIcons'), color: Color(c.colorValue)),
            ),
            title: Text(c.name, style: const TextStyle(color: Colors.white)),
            trailing: PopupMenuButton<String>(
              color: Colors.black87,
              onSelected: (v) => _handleAction(v, c),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleAction(String action, CategoryModel c) {
    if (action == 'edit') {
      Nav.push(context, CategoryFormPage.edit(c));
      return;
    }

    // delete confirmation
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text("Konfirmasi", style: TextStyle(color: Colors.white)),
        content: const Text("Hapus kategori ini?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(onPressed: () async {
            final idx = context.read<CategoryController>().items.indexWhere((item) => item.name == c.name);
            if (idx >= 0) {
              await context.read<CategoryController>().deleteAt(idx);
            }
            if (mounted) Navigator.pop(context);
          }, child: const Text("Hapus", style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }
}