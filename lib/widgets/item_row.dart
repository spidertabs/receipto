import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/receipt.dart';
import '../providers/receipt_provider.dart';
import 'package:provider/provider.dart';

class ItemRow extends StatefulWidget {
  final int index;
  final ReceiptItem item;
  final String currency;

  const ItemRow({
    super.key,
    required this.index,
    required this.item,
    required this.currency,
  });

  @override
  State<ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<ItemRow> {
  late final TextEditingController _nameCtr;
  late final TextEditingController _qtyCtr;
  late final TextEditingController _priceCtr;

  @override
  void initState() {
    super.initState();
    _nameCtr = TextEditingController(text: widget.item.name);
    _qtyCtr = TextEditingController(
        text: widget.item.quantity % 1 == 0
            ? widget.item.quantity.toInt().toString()
            : widget.item.quantity.toString());
    _priceCtr = TextEditingController(
        text: widget.item.unitPrice == 0 ? '' : widget.item.unitPrice.toString());
  }

  @override
  void dispose() {
    _nameCtr.dispose();
    _qtyCtr.dispose();
    _priceCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ReceiptProvider>();
    final total = widget.item.total;
    final fmtTotal =
        '${widget.currency} ${NumberFormat('#,##0').format(total)}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: TextField(
                    controller: _nameCtr,
                    decoration: const InputDecoration(
                      labelText: 'Item name',
                      isDense: true,
                    ),
                    onChanged: (v) =>
                        provider.updateItem(widget.index, name: v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _qtyCtr,
                    decoration: const InputDecoration(
                      labelText: 'Qty',
                      isDense: true,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => provider.updateItem(widget.index,
                        quantity: double.tryParse(v) ?? 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _priceCtr,
                    decoration: const InputDecoration(
                      labelText: 'Unit price',
                      isDense: true,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => provider.updateItem(widget.index,
                        unitPrice: double.tryParse(v) ?? 0),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => provider.removeItem(widget.index),
                  tooltip: 'Remove item',
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '= $fmtTotal',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
