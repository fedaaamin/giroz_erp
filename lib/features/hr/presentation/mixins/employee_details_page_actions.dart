import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/pages/employee_details_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_cv_exporter.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_edit_personal_sheet.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_leave_sheet.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_message_sheet.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

mixin EmployeeDetailsPageActions on State<EmployeeDetailsPage> {
  Employee get employee;
  set employee(Employee value);

  DateTime get dob;
  set dob(DateTime value);

  String get address;
  set address(String value);

  String get location;

  List<HrDocItem> get documents;
  set documents(List<HrDocItem> value);

  Uint8List? get avatarBytes;
  set avatarBytes(Uint8List? value);

  bool get busy;
  set busy(bool value);

  void snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> editPhoto() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    if (bytes.isEmpty) {
      if (!mounted) return;
      snack(AppLocalizations.of(context).couldNotReadImage);
      return;
    }
    setState(() => avatarBytes = Uint8List.fromList(bytes));
    if (!mounted) return;
    snack(AppLocalizations.of(context).profilePhotoUpdated);
  }

  Future<void> message() async {
    final sent = await showHrEmployeeMessageSheet(
      context: context,
      employeeName: employee.name,
      employeeEmail: employee.email,
    );
    if (!sent || !mounted) return;
    snack(AppLocalizations.of(context).messageSentTo(employee.email));
  }

  Future<void> exportCv() async {
    if (busy) return;
    setState(() => busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      await HrEmployeeCvExporter().export(
        employee: employee,
        location: location,
        address: address,
        l10n: l10n,
      );
      snack(l10n.cvExported);
    } catch (e) {
      snack(l10n.exportFailed('$e'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> editPersonal() async {
    final result = await showHrEmployeeEditPersonalSheet(
      context: context,
      employee: employee,
      address: address,
      dateOfBirth: dob,
    );
    if (result == null || !mounted) return;
    setState(() {
      employee = employee.copyWith(
        name: result.name,
        email: result.email,
        phone: result.phone,
      );
      dob = result.dateOfBirth;
      address = result.address;
    });
    snack(AppLocalizations.of(context).personalDetailsSaved);
  }

  Future<void> uploadDoc() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return;
    final file = files.first;
    final name = file.name;
    final sizeBytes = await file.length();
    final sizeMb = (sizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final meta =
        '${DateFormat('MMM d, yyyy').format(DateTime.now())} • $sizeMb MB';
    final ext = p.extension(name).toLowerCase();
    final tone = switch (ext) {
      '.pdf' => HrDocTone.error,
      '.jpg' || '.jpeg' || '.png' || '.webp' => HrDocTone.muted,
      _ => HrDocTone.primary,
    };
    final icon = switch (ext) {
      '.pdf' => Icons.picture_as_pdf_rounded,
      '.jpg' || '.jpeg' || '.png' || '.webp' => Icons.image_outlined,
      _ => Icons.description_outlined,
    };

    Uint8List? bytes;
    String? localPath;
    try {
      bytes = Uint8List.fromList(await file.readAsBytes());
      final root = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(root.path, 'hr_docs', employee.id));
      if (!await dir.exists()) await dir.create(recursive: true);
      localPath = p.join(dir.path, name);
      await File(localPath).writeAsBytes(bytes, flush: true);
    } catch (_) {
      localPath = file.path;
    }

    setState(() {
      documents = [
        HrDocItem(
          name: name,
          meta: meta,
          icon: icon,
          tone: tone,
          localPath: localPath,
          bytes: bytes,
        ),
        ...documents,
      ];
    });
    snack('Uploaded $name');
  }

  Future<void> downloadDoc(HrDocItem doc) async {
    try {
      if (doc.localPath != null && await File(doc.localPath!).exists()) {
        await OpenFilex.open(doc.localPath!);
        snack('Opened ${doc.name}');
        return;
      }
      if (doc.bytes != null) {
        final root = await getApplicationDocumentsDirectory();
        final path = p.join(root.path, 'hr_docs', doc.name);
        await File(path).writeAsBytes(doc.bytes!, flush: true);
        await OpenFilex.open(path);
        snack('Downloaded ${doc.name}');
        return;
      }
      await Clipboard.setData(ClipboardData(text: doc.name));
      if (!mounted) return;
      snack(AppLocalizations.of(context).copiedItem(doc.name));
    } catch (e) {
      if (!mounted) return;
      snack(AppLocalizations.of(context).downloadFailed('$e'));
    }
  }

  Future<void> openLeave({required bool remaining}) {
    return showHrEmployeeLeaveSheet(
      context: context,
      remaining: remaining,
      taken: employee.leaveTaken,
      balance: employee.leaveBalance,
    );
  }
}
