// lib/features/categories/presentation/pages/category_list_page.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../../common/ui/glass/glass_dialog.dart';
import '../../../../common/animations/nav.dart';
import '../../../categories/controller/category_controller.dart';
import '../../../categories/data/models/category_model.dart';
import '../pages/category_form_page.dart';

/// Category list page (MAIN) — Full, final, glass premium style.
/// - Uses CategoryController from features/categories/controller
/// - Integrates GlassDialog for confirmation + success/error
/// - Shows EmptyState when no categories
/// - Safe to add as a new file in your project structure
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
      final ctrl = context.read<CategoryController>();
      ctrl.load();
    } catch (e) {
      _error = "Gagal memuat kategori. ${e.toString()}";
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openAddCategory() {
    Nav.push(context, const CategoryFormPage()).then((r) {
      // refresh after possible create/edit
      _loadCategories();
    });
  }

  Future<void> _confirmDeleteCategory(BuildContext ctx, int index, CategoryModel c) async {
    final confirmed = await GlassDialog.confirm(
      ctx,
      title: 'Hapus Kategori',
      message: 'Yakin ingin menghapus kategori "${c.name}"? Aksi ini tidak bisa dibatalkan.',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      confirmColor: Colors.redAccent,
    );

    if (confirmed == true) {
      try {
        await context.read<CategoryController>().deleteAt(index);
        if (!ctx.mounted) return;
        await GlassDialog.success(ctx, message: 'Kategori dihapus');
        if (!mounted) return;
        _loadCategories();
      } catch (e) {
        if (!ctx.mounted) return;
        await GlassDialog.error(
          ctx,
          message: 'Gagal menghapus kategori: ${e.toString()}',
          onRetry: () => _confirmDeleteCategory(ctx, index, c),
        );
      }
    }
  }

  void _editCategory(CategoryModel c) {
    Nav.push(context, CategoryFormPage.edit(c)).then((_) => _loadCategories());
  }

  Widget _buildList(List<CategoryModel> items) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final c = items[idx];
        final color = Color(c.colorValue);
        return GlassCard(
          borderColor: Colors.white.withOpacity(0.2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          borderRadius: 14,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(
                IconData(c.iconCodePoint, fontFamily: 'MaterialIcons'),
                color: color,
              ),
            ),
            title: Text(c.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: null,
            trailing: PopupMenuButton<String>(
              color: Colors.black87,
              onSelected: (v) => _handleAction(v, idx, c),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
            onTap: () {
              // In some flows tapping a category in the main list might open edit
              _editCategory(c);
            },
          ),
        );
      },
    );
  }

  void _handleAction(String action, int index, CategoryModel c) {
    if (action == 'edit') {
      _editCategory(c);
      return;
    }
    if (action == 'delete') {
      _confirmDeleteCategory(context, index, c);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catCtrl = context.watch<CategoryController>();

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Kategori"),
        floatingActionButton: FloatingActionButton(
          onPressed: _openAddCategory,
          child: const Icon(Icons.add),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? ErrorState(message: _error!, onRetry: _loadCategories)
                  : _contentForController(catCtrl),
        ),
      ),
    );
  }

  Widget _contentForController(CategoryController catCtrl) {
    final items = catCtrl.items;

    if (items.isEmpty) {
      // Example: show optional illustration (development only).
      // Dev image path (from your uploaded files):
      const devImagePath = '/mnt/data/e7366edd-570d-40cd-966b-21478a0c4f24.png';

      Widget? illustration;
      try {
        if (!kIsWeb && File(devImagePath).existsSync()) {
          illustration = Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Image.file(File(devImagePath), width: 160, height: 120, fit: BoxFit.contain),
          );
        }
      } catch (_) {
        illustration = null;
      }

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustration != null) illustration,
            EmptyState(
              icon: Icons.category_rounded,
              title: "Belum ada kategori",
              description: "Buat kategori agar kamu bisa mengelompokkan transaksi dengan rapi.",
              buttonText: "Tambah Kategori",
              onButtonPressed: _openAddCategory,
            ),
          ],
        ),
      );
    }

    return _buildList(items);
  }
}
