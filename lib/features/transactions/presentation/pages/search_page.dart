// lib/features/search/presentation/pages/search_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../transactions/controller/transaction_controller.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../../common/utils/formatter.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';
  bool _loading = false;
  String? _error;
  List<TransactionModel> _results = [];

  Future<void> _search(String q) async {
    setState(() {
      _query = q;
      _loading = true;
      _error = null;
    });

    try {
      final trx = context.read<TransactionController>();
      // simple local search by title or category
      final raw = trx.items;
      final lower = q.toLowerCase();
      _results = raw.where((t) {
        final title = t.title.toLowerCase();
        final cat = t.category.toLowerCase();
        return title.contains(lower) || cat.contains(lower);
      }).toList();
    } catch (e) {
      _error = "Gagal mencari: ${e.toString()}";
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Cari Transaksi"),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // search input
              GlassCard(
                borderColor: Colors.white.withOpacity(0.2),
                borderRadius: 14,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.white70),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration.collapsed(hintText: "Cari judul, catatan, kategori...", hintStyle: TextStyle(color: Colors.white54)),
                        onSubmitted: (v) => _search(v),
                        onChanged: (v) {
                          // optional: live search debounce (ke-simplify)
                        },
                      ),
                    ),
                    IconButton(onPressed: () => _search(_query), icon: const Icon(Icons.send, color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : (_error != null)
                        ? ErrorState(message: _error!, onRetry: () => _search(_query))
                        : _buildResults(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_results.isEmpty) {
      return const EmptyState(
        icon: Icons.search_rounded,
        title: "Tidak ada hasil",
        description: "Coba gunakan kata kunci lain atau periksa ejaan pencarian.",
      );
    }

    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final t = _results[i];
        return ListTile(
          tileColor: Colors.white.withValues(alpha: 0.02),
          leading: CircleAvatar(
            backgroundColor: Colors.white12,
            child: Text(t.isIncome ? "+" : "-", style: const TextStyle(color: Colors.white)),
          ),
          title: Text(t.title, style: const TextStyle(color: Colors.white)),
          trailing: Text(Formatter.currency(t.amount), style: const TextStyle(color: Colors.white)),
        );
      },
    );
  }
}