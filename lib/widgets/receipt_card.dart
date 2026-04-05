import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/receipt.dart';

class ReceiptCard extends StatelessWidget {
  final Receipt receipt;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ReceiptCard({
    super.key,
    required this.receipt,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isBusiness = receipt.mode == ReceiptMode.business;
    final dateStr =
        DateFormat('dd MMM yyyy  •  hh:mm a').format(receipt.createdAt);
    final totalStr =
        '${receipt.currency} ${NumberFormat('#,##0').format(receipt.grandTotal)}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isBusiness ? Colors.blue.shade100 : Colors.teal.shade100,
          child: Icon(
            isBusiness ? Icons.business : Icons.person,
            color: isBusiness ? Colors.blue.shade700 : Colors.teal.shade700,
          ),
        ),
        title: Text(
          isBusiness
              ? receipt.companyName.isEmpty
                  ? 'Business Receipt'
                  : receipt.companyName
              : receipt.senderName.isEmpty
                  ? 'Personal Receipt'
                  : 'From: ${receipt.senderName}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('# ${receipt.receiptNumber}',
                style: const TextStyle(fontSize: 12)),
            Text(dateStr, style: const TextStyle(fontSize: 11)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              totalStr,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              '${receipt.items.length} item${receipt.items.length != 1 ? 's' : ''}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        onTap: onTap,
        isThreeLine: true,
      ),
    );
  }
}
