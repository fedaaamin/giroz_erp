import 'dart:io';

import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class HrEmployeeCvExporter {
  Future<void> export({
    required Employee employee,
    required String location,
    required String address,
    required AppLocalizations l10n,
  }) async {
    final joinFmt = DateFormat('MMM d, yyyy');
    final statusLabel = employee.status.toLowerCase() == 'active'
        ? l10n.activeLabel
        : l10n.inactive;
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              employee.name,
              style: const pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(employee.position),
            pw.Text(employee.email),
            if (employee.phone != null) pw.Text(employee.phone!),
            pw.SizedBox(height: 16),
            pw.Divider(),
            pw.SizedBox(height: 12),
            pw.Text(l10n.departmentPrefix(employee.departmentLabel)),
            pw.Text(l10n.locationPrefix(location)),
            pw.Text(l10n.joinedPrefix(joinFmt.format(employee.hireDate))),
            pw.Text(l10n.statusPrefix(statusLabel)),
            pw.SizedBox(height: 12),
            pw.Text(l10n.addressPrefix(address)),
          ],
        ),
      ),
    );
    final bytes = await doc.save();
    final safe = employee.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = 'CV_$safe.pdf';
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'hr_cvs'));
    if (!await dir.exists()) await dir.create(recursive: true);
    final path = p.join(dir.path, fileName);
    await File(path).writeAsBytes(bytes, flush: true);
    await OpenFilex.open(path, type: 'application/pdf');
  }
}
