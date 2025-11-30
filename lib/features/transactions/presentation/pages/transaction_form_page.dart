// lib/features/transactions/presentation/transaction_form/transaction_form_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/ui/glass/glass_dialog.dart';
import '../../../../common/animations/nav.dart';

import '../../data/models/transaction_model.dart';
import '../../controller/transaction_controller.dart';
import '../pages/category_list_page.dart';

class TransactionFormPage extends StatefulWidget {
  final bool isEdit;
  final TransactionModel? item;

  const TransactionFormPage({super.key})
      : isEdit = false,
        item = null;

  const TransactionFormPage.edit(this.item, {super.key}) : isEdit = true;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleC;
  late TextEditingController amountC;

  String selectedCategory = "Lainnya";
  bool isIncome = false;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.item != null) {
      final t = widget.item!;
      titleC = TextEditingController(text: t.title);
      amountC = TextEditingController(text: t.amount.toString());
      selectedCategory = t.category;
      isIncome = t.isIncome;
      selectedDate = t.date;
    } else {
      titleC = TextEditingController();
      amountC = TextEditingController();
    }
  }

  @override
  void dispose() {
    titleC.dispose();
    amountC.dispose();
    super.dispose();
  }

  Future<void> pickCategory() async {
    final result = await Nav.push(context, const CategoryListPage());
    if (result is String) {
      setState(() => selectedCategory = result);
    }
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      barrierColor: Colors.black54,
    );

    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    final title = titleC.text.trim();
    final amount = int.tryParse(amountC.text.trim()) ?? 0;

    if (amount <= 0) {
      if (mounted) {
        await GlassDialog.error(context, message: "Nominal tidak valid.", onRetry: () {});
      }
      return;
    }

    final newItem = TransactionModel(
      title: title,
      amount: amount,
      category: selectedCategory,
      date: selectedDate,
      isIncome: isIncome,
    );

    final ctrl = context.read<TransactionController>();

    try {
      if (widget.isEdit) {
        final index = ctrl.items.indexOf(widget.item!);
        if (index >= 0) {
          await ctrl.updateAt(index, newItem);
        }
      } else {
        await ctrl.add(newItem);
      }

      await GlassDialog.success(
        context,
        message: widget.isEdit ? "Transaksi berhasil diperbarui." : "Transaksi berhasil ditambahkan.",
      );

      if (mounted) Navigator.pop(context);

    } catch (e) {
      if (mounted) {
        await GlassDialog.error(
          context,
          message: "Gagal menyimpan transaksi.",
          onRetry: save,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: widget.isEdit ? "Edit Transaksi" : "Tambah Transaksi",
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GlassCard(
                  borderColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Nama Transaksi",
                        style: TextStyle(color: Colors.white),
                      ),
                      TextFormField(
                        controller: titleC,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Contoh: Makan siang",
                          hintStyle: TextStyle(color: Colors.white54),
                          border: InputBorder.none,
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                GlassCard(
                  borderColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Nominal",
                        style: TextStyle(color: Colors.white),
                      ),
                      TextFormField(
                        controller: amountC,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Contoh: 25000",
                          hintStyle: TextStyle(color: Colors.white54),
                          border: InputBorder.none,
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                GlassCard(
                  borderColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Jenis", style: TextStyle(color: Colors.white)),
                      Switch(
                        value: isIncome,
                        activeThumbColor: Colors.greenAccent,
                        onChanged: (v) => setState(() => isIncome = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                GestureDetector(
                  onTap: pickCategory,
                  child: GlassCard(
                    borderColor: Colors.white.withOpacity(0.2),
                    padding: const EdgeInsets.all(16),
                    borderRadius: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Kategori", style: TextStyle(color: Colors.white)),
                        Text(
                          selectedCategory,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                GestureDetector(
                  onTap: pickDate,
                  child: GlassCard(
                    borderColor: Colors.white.withOpacity(0.2),
                    padding: const EdgeInsets.all(16),
                    borderRadius: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Tanggal", style: TextStyle(color: Colors.white)),
                        Text(
                          "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(
                  onPressed: save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    widget.isEdit ? "Simpan Perubahan" : "Tambah Transaksi",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
