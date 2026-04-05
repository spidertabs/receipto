import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/receipt.dart';
import '../services/storage_service.dart';

class ReceiptProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  // ── History ───────────────────────────────────────────────────────────────
  List<Receipt> _history = [];
  List<Receipt> get history => List.unmodifiable(_history);

  void loadHistory() {
    _history = StorageService.getAllReceipts();
    notifyListeners();
  }

  Future<void> deleteReceipt(String id) async {
    await StorageService.deleteReceipt(id);
    _history.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  // ── Draft receipt being built ─────────────────────────────────────────────
  Receipt _draft = Receipt(
    id: '',
    mode: ReceiptMode.personal,
    items: [],
    createdAt: DateTime.now(),
    receiptNumber: '',
    currency: 'UGX',
  );

  Receipt get draft => _draft;

  void startNewReceipt() {
    _draft = Receipt(
      id: _uuid.v4(),
      mode: ReceiptMode.personal,
      items: [],
      createdAt: DateTime.now(),
      receiptNumber: _generateReceiptNumber(),
      currency: 'UGX',
    );
    notifyListeners();
  }

  void loadDraftFromReceipt(Receipt receipt) {
    _draft = receipt;
    notifyListeners();
  }

  // ── Draft mutations ───────────────────────────────────────────────────────
  void setMode(ReceiptMode mode) {
    _draft = Receipt(
      id: _draft.id,
      mode: mode,
      items: _draft.items,
      createdAt: _draft.createdAt,
      senderName: _draft.senderName,
      recipientName: _draft.recipientName,
      companyName: _draft.companyName,
      tinNumber: _draft.tinNumber,
      companyAddress: _draft.companyAddress,
      companyPhone: _draft.companyPhone,
      taxRate: _draft.taxRate,
      logoPath: _draft.logoPath,
      receiptNumber: _draft.receiptNumber,
      currency: _draft.currency,
      notes: _draft.notes,
    );
    notifyListeners();
  }

  void updateField(String field, dynamic value) {
    switch (field) {
      case 'senderName':
        _draft.senderName = value;
        break;
      case 'recipientName':
        _draft.recipientName = value;
        break;
      case 'companyName':
        _draft.companyName = value;
        break;
      case 'tinNumber':
        _draft.tinNumber = value;
        break;
      case 'companyAddress':
        _draft.companyAddress = value;
        break;
      case 'companyPhone':
        _draft.companyPhone = value;
        break;
      case 'taxRate':
        _draft.taxRate = value;
        break;
      case 'logoPath':
        _draft.logoPath = value;
        break;
      case 'currency':
        _draft.currency = value;
        break;
      case 'notes':
        _draft.notes = value;
        break;
    }
    notifyListeners();
  }

  // ── Items ─────────────────────────────────────────────────────────────────
  void addItem() {
    _draft.items.add(
      ReceiptItem(name: '', quantity: 1, unitPrice: 0),
    );
    notifyListeners();
  }

  void updateItem(int index, {String? name, double? quantity, double? unitPrice}) {
    final old = _draft.items[index];
    _draft.items[index] = old.copyWith(
      name: name,
      quantity: quantity,
      unitPrice: unitPrice,
    );
    notifyListeners();
  }

  void removeItem(int index) {
    _draft.items.removeAt(index);
    notifyListeners();
  }

  // ── Save ─────────────────────────────────────────────────────────────────
  Future<void> saveCurrentDraft() async {
    await StorageService.saveReceipt(_draft);
    loadHistory();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _generateReceiptNumber() {
    final now = DateTime.now();
    return 'REC-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 10000}';
  }
}
