import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Builds an 80mm thermal-style PDF for one posted document.
abstract final class TrackerInvoicePdfBuilder {
  static Future<pw.Document> build({
    required FieldDocument document,
    required Customer customer,
    required MasterData master,
  }) async {
    final pdf = pw.Document();
    final regularFont = await PdfGoogleFonts.notoNaskhArabicRegular();
    final boldFont = await PdfGoogleFonts.notoNaskhArabicBold();
    final base = pw.TextStyle(
      font: regularFont,
      fontFallback: [regularFont],
      fontSize: 10,
    );
    final title = pw.TextStyle(
      font: boldFont,
      fontFallback: [boldFont],
      fontSize: 14,
    );
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(12),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (_) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: _buildBody(document, customer, master, base, title),
        ),
      ),
    );
    return pdf;
  }

  static pw.Widget _buildBody(
    FieldDocument document,
    Customer customer,
    MasterData master,
    pw.TextStyle base,
    pw.TextStyle title,
  ) {
    final config = master.config;
    final small = base.copyWith(fontSize: 9);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(
          config.companyName,
          textAlign: pw.TextAlign.center,
          style: title,
        ),
        pw.Text(
          config.companyAddress,
          textAlign: pw.TextAlign.center,
          style: small,
        ),
        pw.Text(
          'TRN: ${config.companyTrn}',
          textAlign: pw.TextAlign.center,
          style: small,
        ),
        pw.Divider(),
        pw.Text(
          document.erpNumber,
          textAlign: pw.TextAlign.center,
          style: title.copyWith(fontSize: 16),
        ),
        if (document.salesOrderNumber != null)
          pw.Text(
            document.salesOrderNumber!,
            textAlign: pw.TextAlign.center,
            style: small,
          ),
        pw.Text(customer.name, style: title.copyWith(fontSize: 12)),
        pw.Text(customer.address, style: small),
        pw.SizedBox(height: 8),
        for (final line in document.lines) _buildLineRow(line, master, small),
        pw.Divider(),
        _buildTotalRow('VAT', document.vat),
        _buildTotalRow('TOTAL', document.total, bold: true),
        pw.SizedBox(height: 8),
        pw.Text(
          'Print #${document.printCount + 1}',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 8),
        ),
      ],
    );
  }

  static pw.Widget _buildLineRow(
    CartLine line,
    MasterData master,
    pw.TextStyle style,
  ) {
    final name =
        master.products
            .where((product) => product.id == line.productId)
            .firstOrNull
            ?.name ??
        line.productId;
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Expanded(child: pw.Text(name, style: style)),
        pw.Text(
          '${AppFormat.qty(line.qty)} × ${line.lineTotal.toStringAsFixed(2)}',
          style: style,
        ),
      ],
    );
  }

  static pw.Widget _buildTotalRow(
    String label,
    double value, {
    bool bold = false,
  }) {
    final style = bold
        ? const pw.TextStyle(fontWeight: pw.FontWeight.bold)
        : null;
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value.toStringAsFixed(2), style: style),
      ],
    );
  }
}
