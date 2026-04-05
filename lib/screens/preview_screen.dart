import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/receipt.dart';
import '../providers/receipt_provider.dart';
import '../services/pdf_service.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _saving = false;
  bool _saved = false;

  Future<void> _saveAndExport(BuildContext context) async {
    if (_saving) return;
    setState(() => _saving = true);

    final provider = context.read<ReceiptProvider>();
    await provider.saveCurrentDraft();

    setState(() {
      _saving = false;
      _saved = true;
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Receipt saved!'), backgroundColor: Colors.green),
    );
  }

  Future<void> _sharePdf(Receipt draft) async {
    final bytes = await PdfService.generatePdf(draft);
    await PdfService.sharePdf(bytes, 'receipt_${draft.receiptNumber}.pdf');
  }

  Future<void> _printPdf(Receipt draft) async {
    final bytes = await PdfService.generatePdf(draft);
    await PdfService.previewPdf(bytes, 'receipt_${draft.receiptNumber}.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final draft = provider.draft;
    final isBusiness = draft.mode == ReceiptMode.business;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share PDF',
            onPressed: () => _sharePdf(draft),
          ),
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Print / Download PDF',
            onPressed: () => _printPdf(draft),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Live Preview Card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ReceiptHeader(draft: draft, isBusiness: isBusiness),
                  const Divider(height: 28),
                  _ItemsTable(draft: draft),
                  const SizedBox(height: 12),
                  const Divider(),
                  _TotalsSection(draft: draft, isBusiness: isBusiness),
                  if (draft.notes != null && draft.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Notes:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(draft.notes!,
                        style: TextStyle(color: Colors.grey.shade700)),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Receipto —  Offline & private',
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Action Buttons ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sharePdf(draft),
                    icon: const Icon(Icons.share),
                    label: const Text('Share PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _printPdf(draft),
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saved ? null : () => _saveAndExport(context),
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(_saved ? Icons.check : Icons.save),
                label: Text(_saving
                    ? 'Saving…'
                    : _saved
                        ? 'Saved!'
                        : 'Save to History'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _ReceiptHeader extends StatelessWidget {
  final Receipt draft;
  final bool isBusiness;
  const _ReceiptHeader({required this.draft, required this.isBusiness});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('dd MMM yyyy  •  hh:mm a').format(draft.createdAt);

    if (isBusiness) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child:
                const Center(child: Icon(Icons.business, color: Colors.blue)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.companyName.isEmpty
                      ? 'Company Name'
                      : draft.companyName,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (draft.companyAddress.isNotEmpty)
                  Text(draft.companyAddress,
                      style: const TextStyle(fontSize: 12)),
                if (draft.tinNumber.isNotEmpty)
                  Text('TIN: ${draft.tinNumber}',
                      style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('RECEIPT',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue)),
              Text('# ${draft.receiptNumber}',
                  style: const TextStyle(fontSize: 11)),
              Text(dateStr,
                  style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RECEIPT',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade700)),
            if (draft.senderName.isNotEmpty) Text('From: ${draft.senderName}'),
            if (draft.recipientName.isNotEmpty)
              Text('To: ${draft.recipientName}'),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('# ${draft.receiptNumber}',
                style: const TextStyle(fontSize: 11)),
            Text(dateStr,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}

// ── Items Table ───────────────────────────────────────────────────────────────
class _ItemsTable extends StatelessWidget {
  final Receipt draft;
  const _ItemsTable({required this.draft});

  @override
  Widget build(BuildContext context) {
    if (draft.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('No items added', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300, width: 0.5),
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(1.5),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.blueGrey.shade700),
          children: [
            _hCell('Item'),
            _hCell('Qty'),
            _hCell('Unit Price'),
            _hCell('Total'),
          ],
        ),
        ...draft.items.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          final bg = i % 2 == 0 ? Colors.white : Colors.grey.shade50;
          final fmt = NumberFormat('#,##0');
          return TableRow(
            decoration: BoxDecoration(color: bg),
            children: [
              _dCell(item.name),
              _dCell(item.quantity % 1 == 0
                  ? item.quantity.toInt().toString()
                  : '${item.quantity}'),
              _dCell('${draft.currency} ${fmt.format(item.unitPrice)}'),
              _dCell('${draft.currency} ${fmt.format(item.total)}'),
            ],
          );
        }),
      ],
    );
  }

  Widget _hCell(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12)),
      );

  Widget _dCell(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Text(text, style: const TextStyle(fontSize: 12)),
      );
}

// ── Totals ────────────────────────────────────────────────────────────────────
class _TotalsSection extends StatelessWidget {
  final Receipt draft;
  final bool isBusiness;
  const _TotalsSection({required this.draft, required this.isBusiness});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');
    final cur = draft.currency;

    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 220,
        child: Column(
          children: [
            _row('Subtotal', '$cur ${fmt.format(draft.subtotal)}'),
            if (isBusiness && draft.taxRate > 0)
              _row('Tax (${(draft.taxRate * 100).toStringAsFixed(0)}%)',
                  '$cur ${fmt.format(draft.taxAmount)}'),
            const Divider(),
            _row('GRAND TOTAL', '$cur ${fmt.format(draft.grandTotal)}',
                bold: true),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)
        : const TextStyle(fontSize: 13);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
