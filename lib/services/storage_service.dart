import 'package:hive_flutter/hive_flutter.dart';
import '../models/receipt.dart';

class StorageService {
  static const _boxName = 'receipts';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ReceiptModeAdapter());
    Hive.registerAdapter(ReceiptItemAdapter());
    Hive.registerAdapter(ReceiptAdapter());
    await Hive.openBox<Receipt>(_boxName);
  }

  static Box<Receipt> get _box => Hive.box<Receipt>(_boxName);

  // Save or update a receipt
  static Future<void> saveReceipt(Receipt receipt) async {
    await _box.put(receipt.id, receipt);
  }

  // Get all receipts sorted newest first
  static List<Receipt> getAllReceipts() {
    final list = _box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // Delete a receipt by id
  static Future<void> deleteReceipt(String id) async {
    await _box.delete(id);
  }

  // Get a single receipt
  static Receipt? getReceipt(String id) => _box.get(id);
}
