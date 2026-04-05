import 'package:hive/hive.dart';

part 'receipt.g.dart';

// ── Receipt Mode ──────────────────────────────────────────────────────────────
@HiveType(typeId: 0)
enum ReceiptMode {
  @HiveField(0)
  personal,
  @HiveField(1)
  business,
}

// ── Receipt Item ──────────────────────────────────────────────────────────────
@HiveType(typeId: 1)
class ReceiptItem extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  double quantity;

  @HiveField(2)
  double unitPrice;

  ReceiptItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;

  ReceiptItem copyWith({String? name, double? quantity, double? unitPrice}) {
    return ReceiptItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}

// ── Receipt ───────────────────────────────────────────────────────────────────
@HiveType(typeId: 2)
class Receipt extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  ReceiptMode mode;

  @HiveField(2)
  List<ReceiptItem> items;

  @HiveField(3)
  DateTime createdAt;

  // Personal fields
  @HiveField(4)
  String senderName;

  @HiveField(5)
  String recipientName;

  // Business fields
  @HiveField(6)
  String companyName;

  @HiveField(7)
  String tinNumber;

  @HiveField(8)
  String companyAddress;

  @HiveField(9)
  String companyPhone;

  @HiveField(10)
  double taxRate; // e.g. 0.18 for 18%

  @HiveField(11)
  String? logoPath; // file path to logo image

  @HiveField(12)
  String receiptNumber;

  @HiveField(13)
  String currency;

  @HiveField(14)
  String? notes;

  Receipt({
    required this.id,
    required this.mode,
    required this.items,
    required this.createdAt,
    this.senderName = '',
    this.recipientName = '',
    this.companyName = '',
    this.tinNumber = '',
    this.companyAddress = '',
    this.companyPhone = '',
    this.taxRate = 0.0,
    this.logoPath,
    this.receiptNumber = '',
    this.currency = 'UGX',
    this.notes,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * taxRate;
  double get grandTotal => subtotal + taxAmount;
}
