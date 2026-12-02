import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/documents/tracker_invoice_pdf_builder.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

/// Print / share actions for a posted document (PDF, WhatsApp).
abstract final class TrackerDocumentActions {
  static Future<void> print(
    BuildContext context,
    FieldDocument document,
    Customer customer,
  ) async {
    final master = context.read<TrackerSessionCubit>().state.master;
    if (master == null) return;
    final printingCubit = context.read<TrackerPrintingCubit>();
    final pdf = await TrackerInvoicePdfBuilder.build(
      document: document,
      customer: customer,
      master: master,
    );
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
    await printingCubit.recordPrint(document.uuid);
  }

  static Future<void> sharePdf(
    BuildContext context,
    FieldDocument document,
    Customer customer,
  ) async {
    final master = context.read<TrackerSessionCubit>().state.master;
    if (master == null) return;
    final pdf = await TrackerInvoicePdfBuilder.build(
      document: document,
      customer: customer,
      master: master,
    );
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: '${document.erpNumber}.pdf',
    );
  }

  /// Opens WhatsApp with the document summary; falls back to PDF share.
  static Future<void> shareWhatsApp(
    BuildContext context,
    FieldDocument document,
    Customer customer,
  ) async {
    final phone = customer.phone.replaceAll(RegExp(r'[^0-9]'), '');
    final text = Uri.encodeComponent(
      '${document.erpNumber} — ${Money.format(document.total)}',
    );
    final uri = Uri.parse('https://wa.me/2$phone?text=$text');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!context.mounted) return;
    await sharePdf(context, document, customer);
  }
}
