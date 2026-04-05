// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/receipt.dart';
import '../providers/receipt_provider.dart';
import '../widgets/item_row.dart';
import '../widgets/mode_banner.dart';
import 'preview_screen.dart';

class BuildReceiptScreen extends StatefulWidget {
  const BuildReceiptScreen({super.key});

  @override
  State<BuildReceiptScreen> createState() => _BuildReceiptScreenState();
}

class _BuildReceiptScreenState extends State<BuildReceiptScreen> {
  final _formKey = GlobalKey<FormState>();

  // Personal controllers
  final _senderCtr = TextEditingController();
  final _recipientCtr = TextEditingController();

  // Business controllers
  final _companyCtr = TextEditingController();
  final _tinCtr = TextEditingController();
  final _addressCtr = TextEditingController();
  final _phoneCtr = TextEditingController();
  final _taxCtr = TextEditingController();

  // Shared
  final _notesCtr = TextEditingController();
  String _currency = 'UGX';

  @override
  void initState() {
    super.initState();
    final draft = context.read<ReceiptProvider>().draft;
    _senderCtr.text = draft.senderName;
    _recipientCtr.text = draft.recipientName;
    _companyCtr.text = draft.companyName;
    _tinCtr.text = draft.tinNumber;
    _addressCtr.text = draft.companyAddress;
    _phoneCtr.text = draft.companyPhone;
    _taxCtr.text = draft.taxRate == 0 ? '' : (draft.taxRate * 100).toString();
    _notesCtr.text = draft.notes ?? '';
    _currency = draft.currency;
  }

  @override
  void dispose() {
    _senderCtr.dispose();
    _recipientCtr.dispose();
    _companyCtr.dispose();
    _tinCtr.dispose();
    _addressCtr.dispose();
    _phoneCtr.dispose();
    _taxCtr.dispose();
    _notesCtr.dispose();
    super.dispose();
  }

  void _syncToProvider() {
    final p = context.read<ReceiptProvider>();
    p.updateField('senderName', _senderCtr.text);
    p.updateField('recipientName', _recipientCtr.text);
    p.updateField('companyName', _companyCtr.text);
    p.updateField('tinNumber', _tinCtr.text);
    p.updateField('companyAddress', _addressCtr.text);
    p.updateField('companyPhone', _phoneCtr.text);
    p.updateField(
        'taxRate', (double.tryParse(_taxCtr.text) ?? 0) / 100);
    p.updateField('notes', _notesCtr.text);
    p.updateField('currency', _currency);
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      context.read<ReceiptProvider>().updateField('logoPath', picked.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final draft = provider.draft;
    final isBusiness = draft.mode == ReceiptMode.business;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Build Receipt'),
        actions: [
          TextButton.icon(
            onPressed: () {
              _syncToProvider();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PreviewScreen()),
              );
            },
            icon: const Icon(Icons.visibility),
            label: const Text('Preview'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Mode toggle
            ModeBanner(
              mode: draft.mode,
              onChanged: (m) => provider.setMode(m),
            ),
            const SizedBox(height: 20),

            // Currency picker
            Row(
              children: [
                const Text('Currency:',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _currency,
                  items: const [
                    DropdownMenuItem(value: 'UGX', child: Text('UGX')),
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                    DropdownMenuItem(value: 'KES', child: Text('KES')),
                    DropdownMenuItem(value: 'TZS', child: Text('TZS')),
                    DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                    DropdownMenuItem(value: 'GBP', child: Text('GBP')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _currency = v);
                      provider.updateField('currency', v);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Personal or Business fields ──
            if (!isBusiness) ...[
              _label('Sender name'),
              _tf(_senderCtr, 'e.g. John Hans',
                  onChanged: (v) => provider.updateField('senderName', v)),
              const SizedBox(height: 12),
              _label('Recipient name'),
              _tf(_recipientCtr, 'e.g. Jamillah Mathews',
                  onChanged: (v) =>
                      provider.updateField('recipientName', v)),
            ] else ...[
              // Logo
              ListTile(
                leading: draft.logoPath != null
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.image_outlined),
                title: const Text('Company Logo'),
                subtitle: Text(draft.logoPath != null
                    ? 'Logo selected'
                    : 'Tap to pick from gallery'),
                trailing: const Icon(Icons.chevron_right),
                contentPadding: EdgeInsets.zero,
                onTap: _pickLogo,
              ),
              const SizedBox(height: 8),
              _label('Company name'),
              _tf(_companyCtr, 'e.g. Acme Ltd',
                  onChanged: (v) => provider.updateField('companyName', v)),
              const SizedBox(height: 12),
              _label('TIN / Tax ID'),
              _tf(_tinCtr, 'e.g. 1001234567',
                  onChanged: (v) => provider.updateField('tinNumber', v)),
              const SizedBox(height: 12),
              _label('Address'),
              _tf(_addressCtr, 'e.g. Plot 12 Kampala Road',
                  onChanged: (v) =>
                      provider.updateField('companyAddress', v)),
              const SizedBox(height: 12),
              _label('Phone'),
              _tf(_phoneCtr, 'e.g. +256 700 000000',
                  keyboardType: TextInputType.phone,
                  onChanged: (v) => provider.updateField('companyPhone', v)),
              const SizedBox(height: 12),
              _label('Tax rate (%)'),
              _tf(
                _taxCtr,
                'e.g. 18',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) => provider.updateField(
                    'taxRate', (double.tryParse(v) ?? 0) / 100),
              ),
            ],

            const SizedBox(height: 24),

            // ── Items ──
            Row(
              children: [
                const Text('Items',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => provider.addItem(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ],
            ),

            if (draft.items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text('No items yet — tap Add item',
                      style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ...draft.items.asMap().entries.map(
                    (e) => ItemRow(
                      key: ValueKey('item_${e.key}'),
                      index: e.key,
                      item: e.value,
                      currency: draft.currency,
                    ),
                  ),

            const SizedBox(height: 20),

            // Totals summary
            if (draft.items.isNotEmpty)
              _TotalsSummary(draft: draft),

            const SizedBox(height: 16),

            // Notes
            _label('Notes (optional)'),
            TextField(
              controller: _notesCtr,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Payment instructions, thank you message…',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => provider.updateField('notes', v),
            ),

            const SizedBox(height: 80), // FAB breathing room
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _syncToProvider();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PreviewScreen()),
          );
        },
        icon: const Icon(Icons.visibility),
        label: const Text('Preview & Save'),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
      );

  Widget _tf(
    TextEditingController ctr,
    String hint, {
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) =>
      TextField(
        controller: ctr,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          border: const OutlineInputBorder(),
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        onChanged: onChanged,
      );
}

class _TotalsSummary extends StatelessWidget {
  final Receipt draft;
  const _TotalsSummary({required this.draft});

  @override
  Widget build(BuildContext context) {
    final isBusiness = draft.mode == ReceiptMode.business;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _row('Subtotal', draft.subtotal, draft.currency),
          if (isBusiness && draft.taxRate > 0) ...[
            _row(
                'Tax (${(draft.taxRate * 100).toStringAsFixed(0)}%)',
                draft.taxAmount,
                draft.currency),
          ],
          const Divider(),
          _row('GRAND TOTAL', draft.grandTotal, draft.currency,
              bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, String currency,
      {bool bold = false}) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)
        : const TextStyle();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
              '$currency ${amount.toStringAsFixed(2)}',
              style: style),
        ],
      ),
    );
  }
}
