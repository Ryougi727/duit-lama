import 'package:flutter/material.dart';
import '../../../../common/utils/formatter.dart';
import '../../data/models/transaction_model.dart';

class TransactionItem extends StatelessWidget {
  final TransactionModel data;
  final VoidCallback? onTap;

  const TransactionItem({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = data.isIncome ? Colors.green : Colors.red;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(
          data.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
        ),
      ),
      title: Text(data.title),
      subtitle: Text("${data.category} • ${Formatter.date(data.date)}"),
      trailing: Text(
        Formatter.currency(data.amount),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
