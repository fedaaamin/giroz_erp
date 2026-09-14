import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_leave_line.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_action_sheet.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_body.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';


class EmployeeDetailsPage extends StatefulWidget {
  const EmployeeDetailsPage({super.key, required this.employee});

  final Employee employee;

  @override
  State<EmployeeDetailsPage> createState() => _EmployeeDetailsPageState();
}


class _EmployeeDetailsPageState extends State<EmployeeDetailsPage> {
  late Employee _employee;
  late DateTime _dob;
  late String _address;
  late String _location;
  late List<HrDocItem> _documents;
  Uint8List? _avatarBytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
    final seed = HrEmployeeProfileView.of(_employee);
    _dob = seed.dateOfBirth;
    _address = seed.address;
    _location = seed.location;
    _documents = List<HrDocItem>.from(seed.documents);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _editPhoto() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    if (bytes.isEmpty) {
      if (!mounted) return;
      _snack(AppLocalizations.of(context).couldNotReadImage);
      return;
    }
    setState(() => _avatarBytes = Uint8List.fromList(bytes));
    if (!mounted) return;
    _snack(AppLocalizations.of(context).profilePhotoUpdated);
  }

  Future<void> _message() async {
    final l10n = AppLocalizations.of(context);
    final body = TextEditingController();
    final subject = TextEditingController(text: 'Hello ${_employee.name}');
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HrEmployeeActionSheet(
        title: l10n.message,
        primaryLabel: l10n.send,
        onPrimary: () {
          if (body.text.trim().isEmpty) return;
          Navigator.pop(ctx, true);
        },
        child: Column(
          children: [
            TextField(
              controller: subject,
              decoration: InputDecoration(
                labelText: l10n.subject,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: body,
              minLines: 4,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: l10n.messageTo(_employee.email),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      body.dispose();
      subject.dispose();
    });
    if (sent == true) _snack(l10n.messageSentTo(_employee.email));
  }

  Future<void> _exportCv() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final joinFmt = DateFormat('MMM d, yyyy');
      final statusLabel = _employee.status.toLowerCase() == 'active'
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
                _employee.name,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(_employee.position),
              pw.Text(_employee.email),
              if (_employee.phone != null) pw.Text(_employee.phone!),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Text(l10n.departmentPrefix(_employee.departmentLabel)),
              pw.Text(l10n.locationPrefix(_location)),
              pw.Text(l10n.joinedPrefix(joinFmt.format(_employee.hireDate))),
              pw.Text(l10n.statusPrefix(statusLabel)),
              pw.SizedBox(height: 12),
              pw.Text(l10n.addressPrefix(_address)),
            ],
          ),
        ),
      );
      final bytes = await doc.save();
      final safe = _employee.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final fileName = 'CV_$safe.pdf';
      final root = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(root.path, 'hr_cvs'));
      if (!await dir.exists()) await dir.create(recursive: true);
      final path = p.join(dir.path, fileName);
      await File(path).writeAsBytes(bytes, flush: true);
      await OpenFilex.open(path, type: 'application/pdf');
      _snack(l10n.cvExported);
    } catch (e) {
      _snack(l10n.exportFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editPersonal() async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: _employee.name);
    final email = TextEditingController(text: _employee.email);
    final phone = TextEditingController(text: _employee.phone ?? '');
    final address = TextEditingController(text: _address);
    DateTime dob = _dob;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return HrEmployeeActionSheet(
              title: l10n.editPersonalDetails,
              primaryLabel: l10n.save,
              onPrimary: () {
                if (name.text.trim().isEmpty || email.text.trim().isEmpty) {
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Column(
                children: [
                  TextField(
                    controller: name,
                    decoration: InputDecoration(
                      labelText: l10n.fullName,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: email,
                    decoration: InputDecoration(
                      labelText: l10n.emailAddress,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phone,
                    decoration: InputDecoration(
                      labelText: l10n.phoneNumber,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.dateOfBirth),
                    subtitle: Text(DateFormat('MMMM d, yyyy').format(dob)),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dob,
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setModal(() => dob = picked);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: address,
                    minLines: 2,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.residentialAddress,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      setState(() {
        _employee = _employee.copyWith(
          name: name.text.trim(),
          email: email.text.trim(),
          phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
        );
        _dob = dob;
        _address = address.text.trim();
      });
      _snack(l10n.personalDetailsSaved);
    }
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      name.dispose();
      email.dispose();
      phone.dispose();
      address.dispose();
    });
  }

  Future<void> _uploadDoc() async {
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
      final dir = Directory(p.join(root.path, 'hr_docs', _employee.id));
      if (!await dir.exists()) await dir.create(recursive: true);
      localPath = p.join(dir.path, name);
      await File(localPath).writeAsBytes(bytes, flush: true);
    } catch (_) {
      localPath = file.path;
    }

    setState(() {
      _documents.insert(
        0,
        HrDocItem(
          name: name,
          meta: meta,
          icon: icon,
          tone: tone,
          localPath: localPath,
          bytes: bytes,
        ),
      );
    });
    _snack('Uploaded $name');
  }

  Future<void> _downloadDoc(HrDocItem doc) async {
    try {
      if (doc.localPath != null && await File(doc.localPath!).exists()) {
        await OpenFilex.open(doc.localPath!);
        _snack('Opened ${doc.name}');
        return;
      }
      if (doc.bytes != null) {
        final root = await getApplicationDocumentsDirectory();
        final path = p.join(root.path, 'hr_docs', doc.name);
        await File(path).writeAsBytes(doc.bytes!, flush: true);
        await OpenFilex.open(path);
        _snack('Downloaded ${doc.name}');
        return;
      }
      await Clipboard.setData(ClipboardData(text: doc.name));
      if (!mounted) return;
      _snack(AppLocalizations.of(context).copiedItem(doc.name));
    } catch (e) {
      if (!mounted) return;
      _snack(AppLocalizations.of(context).downloadFailed('$e'));
    }
  }

  Future<void> _openLeave({required bool remaining}) async {
    final l10n = AppLocalizations.of(context);
    final taken = _employee.leaveTaken;
    final balance = _employee.leaveBalance;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HrEmployeeActionSheet(
        title: remaining ? l10n.remainingBalance : l10n.totalLeaveTaken,
        primaryLabel: l10n.close,
        onPrimary: () => Navigator.pop(ctx),
        showCancel: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              remaining
                  ? l10n.daysRemainingAnnual(balance)
                  : l10n.daysTakenThisYear(taken),
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (taken == 0 && !remaining) ...[
              HrLeaveLine(label: l10n.annual, value: '0'),
              HrLeaveLine(label: l10n.sick, value: '0'),
              HrLeaveLine(label: l10n.unpaid, value: '0'),
            ] else if (remaining) ...[
              HrLeaveLine(
                label: l10n.annual,
                value: '${(balance * 0.78).round()}',
              ),
              HrLeaveLine(
                label: l10n.sick,
                value: '${(balance * 0.17).round()}',
              ),
              HrLeaveLine(
                label: l10n.unpaid,
                value: '${balance - (balance * 0.78).round() - (balance * 0.17).round()}',
              ),
            ] else ...[
              HrLeaveLine(
                label: l10n.annual,
                value: '${(taken * 0.67).round()}',
              ),
              HrLeaveLine(
                label: l10n.sick,
                value: '${(taken * 0.25).round()}',
              ),
              HrLeaveLine(
                label: l10n.unpaid,
                value: '${taken - (taken * 0.67).round() - (taken * 0.25).round()}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop(_employee);
      },
      child: AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              HrModuleAppBar(
                title: l10n.hr,
                onHome: () => Navigator.of(context).pop(_employee),
              ),
              Expanded(
                child: HrEmployeeDetailsBody(
                  employee: _employee,
                  location: _location,
                  address: _address,
                  dob: _dob,
                  documents: _documents,
                  avatarBytes: _avatarBytes,
                  busy: _busy,
                  onEditPhoto: _editPhoto,
                  onMessage: _message,
                  onExportCv: _exportCv,
                  onEditPersonal: _editPersonal,
                  onUploadDoc: _uploadDoc,
                  onDownloadDoc: _downloadDoc,
                  onOpenLeave: ({required bool remaining}) =>
                      _openLeave(remaining: remaining),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
