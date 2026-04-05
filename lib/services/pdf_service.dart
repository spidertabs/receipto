import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/receipt.dart';

class PdfService {
  static final _currencyFmt = NumberFormat('#,##0');

  static String _fmt(double amount, String currency) =>
      '$currency ${_currencyFmt.format(amount)}';

  /// Build and return PDF bytes for a receipt
  static Future<Uint8List> generatePdf(Receipt receipt) async {
    final pdf = pw.Document();
    final isBusinessMode = receipt.mode == ReceiptMode.business;

    // Try to load logo if path provided
    pw.MemoryImage? logoImage;
    if (isBusinessMode && receipt.logoPath != null) {
      try {
        final file = File(receipt.logoPath!);
        if (await file.exists()) {
          logoImage = pw.MemoryImage(await file.readAsBytes());
        }
      } catch (_) {}
    }

    final dateStr =
        DateFormat('dd MMM yyyy, hh:mm a').format(receipt.createdAt);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── Header ──
            _buildHeader(receipt, isBusinessMode, logoImage, dateStr),
            pw.SizedBox(height: 24),

            // ── Divider ──
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 12),

            // ── Items Table ──
            _buildItemsTable(receipt),
            pw.SizedBox(height: 12),
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 8),

            // ── Totals ──
            _buildTotals(receipt, isBusinessMode),

            if (receipt.notes != null && receipt.notes!.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              pw.Text('Notes:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(receipt.notes!,
                  style: const pw.TextStyle(color: PdfColors.grey700)),
            ],

            pw.Spacer(),

            // ── Footer ──
            pw.Divider(thickness: 0.5, color: PdfColors.grey300),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.Text(
                'App Credits: Hans, Mathew, John, Jamillah',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
              ),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(
    Receipt receipt,
    bool isBusiness,
    pw.MemoryImage? logo,
    String dateStr,
  ) {
    if (isBusiness) {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Logo
          if (logo != null)
            pw.Container(
              width: 70,
              height: 70,
              child: pw.Image(logo, fit: pw.BoxFit.contain),
            )
          else
            pw.Container(
              width: 70,
              height: 70,
              decoration: pw.BoxDecoration(
                color: PdfColors.blue100,
                border: pw.Border.all(color: PdfColors.blue300),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Center(
                child: pw.Text('LOGO',
                    style: pw.TextStyle(
                        color: PdfColors.blue400,
                        fontWeight: pw.FontWeight.bold)),
              ),
            ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  receipt.companyName.isEmpty
                      ? 'Company Name'
                      : receipt.companyName,
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
                if (receipt.companyAddress.isNotEmpty)
                  pw.Text(receipt.companyAddress,
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
                if (receipt.companyPhone.isNotEmpty)
                  pw.Text('Tel: ${receipt.companyPhone}',
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
                if (receipt.tinNumber.isNotEmpty)
                  pw.Text('TIN: ${receipt.tinNumber}',
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('RECEIPT',
                  style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800)),
              pw.Text('# ${receipt.receiptNumber}',
                  style: const pw.TextStyle(
                      fontSize: 11, color: PdfColors.grey600)),
              pw.SizedBox(height: 4),
              pw.Text(dateStr,
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey500)),
            ],
          ),
        ],
      );
    }

    // Personal header
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('RECEIPT',
                style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.teal800)),
            pw.SizedBox(height: 4),
            if (receipt.senderName.isNotEmpty)
              pw.Text('From: ${receipt.senderName}',
                  style: const pw.TextStyle(fontSize: 11)),
            if (receipt.recipientName.isNotEmpty)
              pw.Text('To: ${receipt.recipientName}',
                  style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('# ${receipt.receiptNumber}',
                style:
                    const pw.TextStyle(fontSize: 11, color: PdfColors.grey600)),
            pw.Text(dateStr,
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(Receipt receipt) {
    const headerStyle = pw.TextStyle(color: PdfColors.white);
    const headerDecoration = pw.BoxDecoration(color: PdfColors.blueGrey700);

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(4),
        1: const pw.FlexColumnWidth(1.5),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(2),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: headerDecoration,
          children: [
            _cell('Item', bold: true, style: headerStyle),
            _cell('Qty', bold: true, style: headerStyle),
            _cell('Unit Price', bold: true, style: headerStyle),
            _cell('Total', bold: true, style: headerStyle),
          ],
        ),
        // Data rows
        ...receipt.items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final bg = i % 2 == 0 ? PdfColors.white : PdfColors.grey50;
          return pw.TableRow(
            decoration: pw.BoxDecoration(color: bg),
            children: [
              _cell(item.name),
              _cell(item.quantity % 1 == 0
                  ? item.quantity.toInt().toString()
                  : item.quantity.toString()),
              _cell(_fmt(item.unitPrice, receipt.currency)),
              _cell(_fmt(item.total, receipt.currency)),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _buildTotals(Receipt receipt, bool isBusiness) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.SizedBox(
        width: 220,
        child: pw.Column(
          children: [
            _totalRow('Subtotal', _fmt(receipt.subtotal, receipt.currency)),
            if (isBusiness && receipt.taxRate > 0) ...[
              _totalRow('Tax (${(receipt.taxRate * 100).toStringAsFixed(0)}%)',
                  _fmt(receipt.taxAmount, receipt.currency)),
            ],
            pw.Divider(thickness: 1),
            _totalRow(
              'GRAND TOTAL',
              _fmt(receipt.grandTotal, receipt.currency),
              bold: true,
              fontSize: 13,
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _totalRow(String label, String value,
      {bool bold = false, double fontSize = 11}) {
    final style = bold
        ? pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: fontSize)
        : pw.TextStyle(fontSize: fontSize);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static pw.Widget _cell(String text,
      {bool bold = false, pw.TextStyle? style}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        style: style ??
            (bold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null),
      ),
    );
  }

  /// Open the system share / print sheet for the PDF
  static Future<void> sharePdf(Uint8List bytes, String fileName) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  /// Open the PDF in a full-screen preview with print/share toolbar
  static Future<void> previewPdf(Uint8List bytes, String fileName) async {
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }
}
