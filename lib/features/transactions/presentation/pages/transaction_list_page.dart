// lib/features/transactions/presentation/pages/transaction_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../../common/ui/glass/glass_dialog.dart';
import '../../../../common/animations/nav.dart';

import '../../../transactions/controller/transaction_controller.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../pages/transaction_form_page.dart';
import '../../../../common/utils/formatter.dart';

/// TransactionListPage - Full, glass-premium UI.
/// - Pull to refresh
/// - Search & simple filter chips (All / Income / Expense)
/// - Add FAB -> TransactionFormPage
/// - Edit by tapping item -> TransactionFormPage.edit(...)
/// - Delete with confirmation using GlassDialog.confirm
class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  bool _loading = true;
  String? _error;
  String _query = '';
  _FilterMode _filter = _FilterMode.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ctrl = context.read<TransactionController>();
      // controller.load() is synchronous in your controller; wrap for consistency
      ctrl.load();
    } catch (e) {
      _error = 'Gagal memuat transaksi: ${e.toString()}';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      await context.read<TransactionController>().refresh();
    } catch (e) {
      _error = 'Gagal menyegarkan: ${e.toString()}';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _gotoAdd() {
    Nav.push(context, const TransactionFormPage()).then((_) => _load());
  }

  void _gotoEdit(TransactionModel t) {
    Nav.push(context, TransactionFormPage.edit(t)).then((_) => _load());
  }

  Future<void> _confirmDelete(TransactionModel t) async {
    final ctrl = context.read<TransactionController>();
    final index = ctrl.items.indexOf(t);
    if (index < 0) {
      // fallback: reload and return
      await _load();
      return;
    }

    if (!mounted) return;
    final confirmed = await GlassDialog.confirm(
      context,
      title: 'Hapus Transaksi',
      message: 'Yakin ingin menghapus transaksi "${t.title}"?',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      confirmColor: Colors.redAccent,
    );

    if (confirmed == true) {
      try {
        await ctrl.deleteAt(index);
        if (mounted) {
          await GlassDialog.success(context, message: 'Transaksi berhasil dihapus');
        }
        await _load();
      } catch (e) {
        if (mounted) {
          await GlassDialog.error(
            context,
            message: 'Gagal menghapus: ${e.toString()}',
            onRetry: () => _confirmDelete(t),
          );
        }
      }
    }
  }

  // local search + filter
  List<TransactionModel> _applyQueryAndFilter(List<TransactionModel> src) {
    List<TransactionModel> out = List.from(src);
    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      out = out.where((t) {
        final title = t.title.toLowerCase();
        final cat = t.category.toLowerCase();
        return title.contains(q) || cat.contains(q);
      }).toList();
    }

    if (_filter == _FilterMode.income) {
      out = out.where((t) => t.isIncome).toList();
    } else if (_filter == _FilterMode.expense) {
      out = out.where((t) => !t.isIncome).toList();
    }

    // newest first (by date)
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  Widget _buildSearchBar() {
    return GlassCard(
      borderColor: Colors.white.withOpacity(0.2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: 14,
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.white70),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration.collapsed(
                hintText: 'Cari judul atau kategori...',
                hintStyle: TextStyle(color: Colors.white54),
              ),
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (_) => setState(() {}),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              onPressed: () => setState(() => _query = ''),
              icon: const Icon(Icons.close, color: Colors.white70),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Semua'),
          selected: _filter == _FilterMode.all,
          onSelected: (_) => setState(() => _filter = _FilterMode.all),
          backgroundColor: Colors.white12,
          selectedColor: Colors.white24,
          labelStyle: const TextStyle(color: Colors.white),
        ),
        ChoiceChip(
          label: const Text('Pemasukan'),
          selected: _filter == _FilterMode.income,
          onSelected: (_) => setState(() => _filter = _FilterMode.income),
          backgroundColor: Colors.green.withValues(alpha: 0.12),
          selectedColor: Colors.green.withValues(alpha: 0.22),
          labelStyle: const TextStyle(color: Colors.white),
        ),
        ChoiceChip(
          label: const Text('Pengeluaran'),
          selected: _filter == _FilterMode.expense,
          onSelected: (_) => setState(() => _filter = _FilterMode.expense),
          backgroundColor: Colors.red.withValues(alpha: 0.12),
          selectedColor: Colors.red.withValues(alpha: 0.22),
          labelStyle: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildList(List<TransactionModel> items) {
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.payment_rounded,
        title: "Belum ada transaksi",
        description: "Tambahkan transaksi pertamamu untuk mulai mencatat pengeluaran dan pemasukan.",
        buttonText: "Tambah Transaksi",
        onButtonPressed: _gotoAdd,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final t = items[idx];
        // Use a TransactionCard if you have it; otherwise fallback to a glass list tile
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _gotoEdit(t),
          child: GlassCard(
            borderColor: Colors.white.withOpacity(0.2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            borderRadius: 14,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: (t.isIncome ? Colors.greenAccent : Colors.redAccent).withValues(alpha: 0.12),
                  child: Text(
                    t.isIncome ? '+' : '-',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.category,
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatter.currency(t.amount),
                      style: TextStyle(
                        color: t.isIncome ? Colors.greenAccent : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatter.dateShort(t.date),
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _gotoEdit(t),
                          icon: const Icon(Icons.edit, color: Colors.white70, size: 18),
                        ),
                        IconButton(
                          onPressed: () => _confirmDelete(t),
                          icon: const Icon(Icons.delete_outline, color: Colors.white70, size: 18),
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    final ctrl = context.watch<TransactionController>();
    final visible = _applyQueryAndFilter(ctrl.items);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          const SizedBox(height: 10),
          _buildFilterChips(),
          const SizedBox(height: 12),
          Expanded(child: _buildList(visible)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Transaksi"),
        floatingActionButton: FloatingActionButton(
          onPressed: _gotoAdd,
          child: const Icon(Icons.add),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? ErrorState(message: _error!, onRetry: _load)
                  : _buildBody(),
        ),
      ),
    );
  }
}

enum _FilterMode { all, income, expense }
