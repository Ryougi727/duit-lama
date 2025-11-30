// lib/features/transactions/presentation/transaction_list_page.dart
import 'package:duit_lama/common/animations/nav.dart';
import 'package:duit_lama/features/transactions/controller/transaction_controller.dart';
import 'package:duit_lama/features/transactions/data/models/transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import 'pages/transaction_form_page.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ctrl = context.read<TransactionController>();
      ctrl.load();
    } catch (e) {
      _error = "Gagal memuat transaksi. ${e.toString()}";
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _navigateToAddTransaction() {
    Nav.push(context, const TransactionFormPage());
  }

  @override
  Widget build(BuildContext context) {
    final trxCtrl = context.watch<TransactionController>();

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Transaksi"),
        floatingActionButton: FloatingActionButton(
          onPressed: _navigateToAddTransaction,
          child: const Icon(Icons.add),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? ErrorState(message: _error!, onRetry: _loadTransactions)
                  : _buildContent(trxCtrl),
        ),
      ),
    );
  }

  Widget _buildContent(TransactionController trxCtrl) {
    final List<TransactionModel> items = trxCtrl.items;

    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.payment_rounded,
        title: "Belum ada transaksi",
        description: "Tambahkan transaksi pertamamu untuk mulai mencatat pengeluaran dan pemasukan.",
        buttonText: "Tambah Transaksi",
        onButtonPressed: _navigateToAddTransaction,
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final t = items[idx];
        return GestureDetector(
          onTap: () => _showDetails(t),
          child: GlassCard(
            borderColor: Colors.white.withOpacity(0.2),
            borderRadius: 12,
            padding: const EdgeInsets.all(12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: t.isIncome 
                    ? Colors.green.withValues(alpha: 0.2) 
                    : Colors.red.withValues(alpha: 0.2),
                child: Text(
                  t.isIncome ? '+' : '-',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(t.title, style: const TextStyle(color: Colors.white)),
              subtitle: Text(t.category, style: const TextStyle(color: Colors.white70)),
              trailing: Text(
                'Rp ${t.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: t.isIncome ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDetails(TransactionModel t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return GlassCard(
          borderColor: Colors.white.withOpacity(0.2),
          borderRadius: 16,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text("Nominal", style: TextStyle(color: Colors.white70))),
                  Text("Rp ${t.amount.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white)),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

}