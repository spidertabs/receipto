// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReceiptItemAdapter extends TypeAdapter<ReceiptItem> {
  @override
  final int typeId = 1;

  @override
  ReceiptItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReceiptItem(
      name: fields[0] as String,
      quantity: fields[1] as double,
      unitPrice: fields[2] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ReceiptItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.quantity)
      ..writeByte(2)
      ..write(obj.unitPrice);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReceiptAdapter extends TypeAdapter<Receipt> {
  @override
  final int typeId = 2;

  @override
  Receipt read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Receipt(
      id: fields[0] as String,
      mode: fields[1] as ReceiptMode,
      items: (fields[2] as List).cast<ReceiptItem>(),
      createdAt: fields[3] as DateTime,
      senderName: fields[4] as String,
      recipientName: fields[5] as String,
      companyName: fields[6] as String,
      tinNumber: fields[7] as String,
      companyAddress: fields[8] as String,
      companyPhone: fields[9] as String,
      taxRate: fields[10] as double,
      logoPath: fields[11] as String?,
      receiptNumber: fields[12] as String,
      currency: fields[13] as String,
      notes: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Receipt obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.mode)
      ..writeByte(2)
      ..write(obj.items)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.senderName)
      ..writeByte(5)
      ..write(obj.recipientName)
      ..writeByte(6)
      ..write(obj.companyName)
      ..writeByte(7)
      ..write(obj.tinNumber)
      ..writeByte(8)
      ..write(obj.companyAddress)
      ..writeByte(9)
      ..write(obj.companyPhone)
      ..writeByte(10)
      ..write(obj.taxRate)
      ..writeByte(11)
      ..write(obj.logoPath)
      ..writeByte(12)
      ..write(obj.receiptNumber)
      ..writeByte(13)
      ..write(obj.currency)
      ..writeByte(14)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReceiptModeAdapter extends TypeAdapter<ReceiptMode> {
  @override
  final int typeId = 0;

  @override
  ReceiptMode read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReceiptMode.personal;
      case 1:
        return ReceiptMode.business;
      default:
        return ReceiptMode.personal;
    }
  }

  @override
  void write(BinaryWriter writer, ReceiptMode obj) {
    switch (obj) {
      case ReceiptMode.personal:
        writer.writeByte(0);
        break;
      case ReceiptMode.business:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptModeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
