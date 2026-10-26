import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class SalesOrderPdfService {
  const SalesOrderPdfService();

  Future<Uint8List> buildBytes(SalesOrder order) async {
    final money = NumberFormat('#,##0.00');
    final dateFmt = DateFormat.yMMMd();
    final hasLines = order.lineItems.isNotEmpty;
    final subtotal = hasLines ? order.itemsSubtotal : order.amount;
    final tax = hasLines ? order.taxAmount : 0.0;
    final shipping = hasLines ? order.shippingFee : 0.0;
    final total = hasLines ? order.grandTotal : order.amount;

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'GIROZ ERP',
                    style: const pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFF0058BE),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Sales Order',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    '#${order.number}',
                    style: const pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    order.status,
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _label('Customer'),
                    pw.Text(
                      order.customerName,
                      style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    if (order.primaryContact != null)
                      pw.Text('Contact: ${order.primaryContact}'),
                    if (order.billingAddress != null) ...[
                      pw.SizedBox(height: 8),
                      _label('Billing Address'),
                      pw.Text(order.billingAddress!),
                    ],
                    if (order.shippingAddress != null) ...[
                      pw.SizedBox(height: 8),
                      _label('Shipping Address'),
                      pw.Text(order.shippingAddress!),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _label('Order Date'),
                    pw.Text(dateFmt.format(order.orderDate)),
                    pw.SizedBox(height: 8),
                    _label('Sales Person'),
                    pw.Text(order.salesRep ?? '—'),
                    if (order.quotationNumber != null) ...[
                      pw.SizedBox(height: 8),
                      _label('Quotation'),
                      pw.Text('#${order.quotationNumber}'),
                    ],
                    if (order.paymentTerms != null) ...[
                      pw.SizedBox(height: 8),
                      _label('Payment Terms'),
                      pw.Text(order.paymentTerms!),
                    ],
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Line Items',
            style: const pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          if (order.lineItems.isEmpty)
            pw.Text('No line items')
          else
            pw.TableHelper.fromTextArray(
              headers: const ['#', 'Item', 'Qty', 'Unit Price', 'Subtotal'],
              data: [
                for (var i = 0; i < order.lineItems.length; i++)
                  [
                    '${i + 1}',
                    order.lineItems[i].name,
                    salesOrderLineQuantityText(order.lineItems[i]).combined,
                    money.format(order.lineItems[i].unitPrice),
                    money.format(order.lineItems[i].displayTotal),
                  ],
              ],
              headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF0058BE),
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {
                0: pw.Alignment.center,
                2: pw.Alignment.center,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
              },
            ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 220,
              child: pw.Column(
                children: [
                  _moneyRow('Subtotal', money.format(subtotal)),
                  _moneyRow(
                    'Tax (${order.taxPercent.toStringAsFixed(0)}%)',
                    money.format(tax),
                  ),
                  _moneyRow('Shipping', money.format(shipping)),
                  pw.Divider(),
                  _moneyRow(
                    'Total (${order.currency})',
                    money.format(total),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          if (order.notes != null && order.notes!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 24),
            _label('Notes'),
            pw.Text(order.notes!),
          ],
        ],
      ),
    );
    return doc.save();
  }

  Future<String> downloadAndOpen(SalesOrder order) async {
    final bytes = await buildBytes(order);
    final fileName = _safePdfName(order.number);

    // Mobile: FilePicker.saveFile returns a content URI path that OpenFilex
    // cannot open. Always persist to a real filesystem path first.
    final dir = await getApplicationDocumentsDirectory();
    final ordersDir = Directory(p.join(dir.path, 'sales_orders'));
    if (!await ordersDir.exists()) {
      await ordersDir.create(recursive: true);
    }
    final path = p.join(ordersDir.path, fileName);
    await File(path).writeAsBytes(bytes, flush: true);

    if (!Platform.isAndroid && !Platform.isIOS) {
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Save Sales Order PDF',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (savedUri != null) {
        final savedPath = savedUri.scheme == 'file' || savedUri.scheme.isEmpty
            ? savedUri.toFilePath()
            : savedUri.toString();
        final out = File(savedPath);
        if (!await out.exists() || await out.length() == 0) {
          await out.writeAsBytes(bytes, flush: true);
        }
        final desktopOpen = await OpenFilex.open(
          savedPath,
          type: 'application/pdf',
        );
        if (desktopOpen.type != ResultType.done) {
          // Still return saved path even if no PDF viewer.
          return savedPath;
        }
        return savedPath;
      }
    }

    final result = await OpenFilex.open(path, type: 'application/pdf');
    if (result.type == ResultType.fileNotFound ||
        result.type == ResultType.permissionDenied ||
        result.type == ResultType.error) {
      throw StateError(result.message);
    }
    return path;
  }

  String _safePdfName(String number) {
    final raw = number.replaceAll('#', '').trim();
    final safe = raw.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final base = safe.isEmpty ? 'sales_order' : safe;
    return base.toLowerCase().endsWith('.pdf') ? base : '$base.pdf';
  }

  pw.Widget _label(String text) {
    return pw.Text(
      text.toUpperCase(),
      style: const pw.TextStyle(
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.grey600,
        letterSpacing: 0.6,
      ),
    );
  }

  pw.Widget _moneyRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
