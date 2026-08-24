import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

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
  late List<_DocItem> _documents;
  Uint8List? _avatarBytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
    final seed = _EmployeeProfileView.of(_employee);
    _dob = seed.dateOfBirth;
    _address = seed.address;
    _location = seed.location;
    _documents = List<_DocItem>.from(seed.documents);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _editPhoto() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result == null || result.files.isEmpty) return;
    final bytes = await result.files.first.readAsBytes();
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
      builder: (ctx) => _ActionSheet(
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
            return _ActionSheet(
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
    final result = await FilePicker.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final name = file.name;
    final sizeMb = ((file.size) / (1024 * 1024)).toStringAsFixed(1);
    final meta =
        '${DateFormat('MMM d, yyyy').format(DateTime.now())} • $sizeMb MB';
    final ext = p.extension(name).toLowerCase();
    final tone = switch (ext) {
      '.pdf' => _DocTone.error,
      '.jpg' || '.jpeg' || '.png' || '.webp' => _DocTone.muted,
      _ => _DocTone.primary,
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
        _DocItem(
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

  Future<void> _downloadDoc(_DocItem doc) async {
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
      builder: (ctx) => _ActionSheet(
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
              _LeaveLine(label: l10n.annual, value: '0'),
              _LeaveLine(label: l10n.sick, value: '0'),
              _LeaveLine(label: l10n.unpaid, value: '0'),
            ] else if (remaining) ...[
              _LeaveLine(
                label: l10n.annual,
                value: '${(balance * 0.78).round()}',
              ),
              _LeaveLine(
                label: l10n.sick,
                value: '${(balance * 0.17).round()}',
              ),
              _LeaveLine(
                label: l10n.unpaid,
                value: '${balance - (balance * 0.78).round() - (balance * 0.17).round()}',
              ),
            ] else ...[
              _LeaveLine(
                label: l10n.annual,
                value: '${(taken * 0.67).round()}',
              ),
              _LeaveLine(
                label: l10n.sick,
                value: '${(taken * 0.25).round()}',
              ),
              _LeaveLine(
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = _EmployeeProfileView.of(_employee);
    final joinFmt = DateFormat('MMM d, yyyy');
    final dobFmt = DateFormat('MMMM d, yyyy');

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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    _ProfileHeaderCard(
                      employee: _employee.localized(context),
                      location: _location.mock(context),
                      joinLabel: joinFmt.format(_employee.hireDate),
                      avatarBytes: _avatarBytes,
                      isDark: isDark,
                      scheme: scheme,
                      onEditPhoto: _editPhoto,
                      onMessage: _message,
                      onExportCv: _busy ? null : _exportCv,
                    ),
                    const SizedBox(height: 16),
                    _LeaveStatCard(
                      icon: Icons.calendar_today_rounded,
                      iconBg: const Color(0xFFD5E3FC),
                      iconColor: const Color(0xFF57657A),
                      label: l10n.totalLeaveTaken,
                      value: l10n.daysCount(profile.leaveTaken),
                      valueColor:
                          isDark ? scheme.onSurface : AppColors.onSurface,
                      isDark: isDark,
                      scheme: scheme,
                      onTap: () => _openLeave(remaining: false),
                    ),
                    const SizedBox(height: 12),
                    _LeaveStatCard(
                      icon: Icons.event_available_rounded,
                      iconBg: const Color(0xFF2563EB),
                      iconColor: Colors.white,
                      label: l10n.remainingBalance,
                      value: l10n.daysCount(profile.leaveBalance),
                      valueColor: AppColors.secondary,
                      isDark: isDark,
                      scheme: scheme,
                      onTap: () => _openLeave(remaining: true),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: l10n.personalDetails,
                      isDark: isDark,
                      scheme: scheme,
                      trailing: TextButton.icon(
                        onPressed: _editPersonal,
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: Text(l10n.edit),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.secondary,
                        ),
                      ),
                      child: Column(
                        children: [
                          _DetailField(
                            label: l10n.fullName,
                            value: _employee.name.mock(context),
                            scheme: scheme,
                          ),
                          _DetailField(
                            label: l10n.emailAddress,
                            value: _employee.email,
                            scheme: scheme,
                          ),
                          _DetailField(
                            label: l10n.phoneNumber,
                            value: _employee.phone ?? '—',
                            scheme: scheme,
                          ),
                          _DetailField(
                            label: l10n.dateOfBirth,
                            value: dobFmt.format(_dob),
                            scheme: scheme,
                          ),
                          _DetailField(
                            label: l10n.residentialAddress,
                            value: _address.mock(context),
                            scheme: scheme,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: l10n.employmentInfo,
                      isDark: isDark,
                      scheme: scheme,
                      child: Column(
                        children: [
                          _InfoMiniCard(
                            icon: Icons.work_outline_rounded,
                            label: l10n.employmentType,
                            isDark: isDark,
                            scheme: scheme,
                            child: Text(
                              profile.employmentType.mock(context),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _InfoMiniCard(
                            icon: Icons.event_available_outlined,
                            label: l10n.probationStatus,
                            isDark: isDark,
                            scheme: scheme,
                            child: Text(
                              profile.probationStatus.mock(context),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _InfoMiniCard(
                            icon: Icons.supervisor_account_outlined,
                            label: l10n.reportingManager,
                            isDark: isDark,
                            scheme: scheme,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: AppColors.secondary
                                      .withValues(alpha: 0.15),
                                  child: Text(
                                    profile.managerName
                                        .split(' ')
                                        .take(2)
                                        .map((e) => e.isEmpty ? '' : e[0])
                                        .join(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    profile.managerName.mock(context),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? scheme.onSurface
                                          : AppColors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _RoleHistoryTable(
                            rows: profile.roleHistory,
                            isDark: isDark,
                            scheme: scheme,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: l10n.documents,
                      isDark: isDark,
                      scheme: scheme,
                      trailing: FilledButton.icon(
                        onPressed: _uploadDoc,
                        icon: const Icon(Icons.upload_rounded, size: 18),
                        label: Text(l10n.uploadNew),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < _documents.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _DocumentRow(
                              doc: _documents[i],
                              scheme: scheme,
                              isDark: isDark,
                              onDownload: () => _downloadDoc(_documents[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaveLine extends StatelessWidget {
  const _LeaveLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$value days', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ActionSheet extends StatelessWidget {
  const _ActionSheet({
    required this.title,
    required this.primaryLabel,
    required this.onPrimary,
    required this.child,
    this.showCancel = true,
  });

  final String title;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final Widget child;
  final bool showCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: isDark ? scheme.surface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                child,
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (showCancel) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l10n.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: onPrimary,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: Text(primaryLabel),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmployeeProfileView {
  const _EmployeeProfileView({
    required this.location,
    required this.dateOfBirth,
    required this.address,
    required this.employmentType,
    required this.probationStatus,
    required this.managerName,
    required this.leaveTaken,
    required this.leaveBalance,
    required this.roleHistory,
    required this.documents,
  });

  final String location;
  final DateTime dateOfBirth;
  final String address;
  final String employmentType;
  final String probationStatus;
  final String managerName;
  final int leaveTaken;
  final int leaveBalance;
  final List<_RoleHistoryRow> roleHistory;
  final List<_DocItem> documents;

  factory _EmployeeProfileView.of(Employee e) {
    final year = e.hireDate.year;
    return _EmployeeProfileView(
      location: 'Cairo, Egypt',
      dateOfBirth: DateTime(1991, 9, 24),
      address: '12 Nile Corniche, Cairo, Egypt',
      employmentType: e.contractType == 'Full-time'
          ? 'Full-Time Permanent'
          : e.contractType,
      probationStatus: 'Completed',
      managerName: 'Julian Thorne',
      leaveTaken: e.leaveTaken,
      leaveBalance: e.leaveBalance,
      roleHistory: [
        _RoleHistoryRow(
          role: e.position,
          period: '${year + 2} - Present',
          type: 'Promotion',
          highlight: true,
        ),
        _RoleHistoryRow(
          role: 'HR Coordinator',
          period: '$year - ${year + 2}',
          type: 'New Hire',
          highlight: false,
        ),
      ],
      documents: const [
        _DocItem(
          name: 'Employment_Contract.pdf',
          meta: 'Mar 12, 2019 • 2.4 MB',
          icon: Icons.picture_as_pdf_rounded,
          tone: _DocTone.error,
        ),
        _DocItem(
          name: 'ID_Passport_Copy.pdf',
          meta: 'Mar 14, 2019 • 1.1 MB',
          icon: Icons.description_outlined,
          tone: _DocTone.secondary,
        ),
        _DocItem(
          name: 'Degree_Certificate.pdf',
          meta: 'Mar 15, 2019 • 4.2 MB',
          icon: Icons.verified_outlined,
          tone: _DocTone.primary,
        ),
        _DocItem(
          name: 'Profile_Photo_HighRes.jpg',
          meta: 'Oct 05, 2023 • 8.9 MB',
          icon: Icons.image_outlined,
          tone: _DocTone.muted,
        ),
      ],
    );
  }
}

class _RoleHistoryRow {
  const _RoleHistoryRow({
    required this.role,
    required this.period,
    required this.type,
    required this.highlight,
  });

  final String role;
  final String period;
  final String type;
  final bool highlight;
}

enum _DocTone { error, secondary, primary, muted }

class _DocItem {
  const _DocItem({
    required this.name,
    required this.meta,
    required this.icon,
    required this.tone,
    this.localPath,
    this.bytes,
  });

  final String name;
  final String meta;
  final IconData icon;
  final _DocTone tone;
  final String? localPath;
  final Uint8List? bytes;
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.employee,
    required this.location,
    required this.joinLabel,
    required this.isDark,
    required this.scheme,
    required this.onEditPhoto,
    required this.onMessage,
    required this.onExportCv,
    this.avatarBytes,
  });

  final Employee employee;
  final String location;
  final String joinLabel;
  final bool isDark;
  final ColorScheme scheme;
  final Uint8List? avatarBytes;
  final VoidCallback onEditPhoto;
  final VoidCallback onMessage;
  final VoidCallback? onExportCv;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initials = employee.name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final active = employee.status.toLowerCase() == 'active';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  border: Border.all(color: const Color(0xFFDEE8FF), width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: avatarBytes != null
                    ? Image.memory(avatarBytes!, fit: BoxFit.cover, width: 128, height: 128)
                    : Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                        ),
                      ),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: Material(
                  color: const Color(0xFF004AC6),
                  shape: const CircleBorder(),
                  elevation: 3,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onEditPhoto,
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            employee.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              height: 36 / 28,
              fontWeight: FontWeight.w700,
              color: isDark ? scheme.onSurface : const Color(0xFF111C2D),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD5E3FC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  employee.id,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBE1FF),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  employee.position.mock(context),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF004AC6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onMessage,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF004AC6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.message,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onExportCv,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.onSurfaceVariant,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.exportCv,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetaCell(
                  label: l10n.department,
                  value: employee.departmentLabel,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: _MetaCell(
                  label: l10n.location,
                  value: location,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetaCell(
                  label: l10n.joinDate,
                  value: joinLabel,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFF006A60)
                                : scheme.onSurfaceVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          active ? l10n.activeLabel : l10n.inactive,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? const Color(0xFF006A60)
                                : (isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({
    required this.label,
    required this.value,
    required this.scheme,
    required this.isDark,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _LeaveStatCard extends StatelessWidget {
  const _LeaveStatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.isDark,
    required this.scheme,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? scheme.surfaceContainerHigh : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: valueColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.25),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    required this.isDark,
    required this.scheme,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            color: isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.35)
                : const Color(0xFFF0F3FF).withValues(alpha: 0.5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(child: trailing!),
                ],
              ],
            ),
          ),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    required this.scheme,
    this.isLast = false,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
              ),
            ),
            child: Text(value, style: TextStyle(fontSize: 16, color: scheme.onSurface)),
          ),
        ],
      ),
    );
  }
}

class _InfoMiniCard extends StatelessWidget {
  const _InfoMiniCard({
    required this.icon,
    required this.label,
    required this.child,
    required this.isDark,
    required this.scheme,
  });

  final IconData icon;
  final String label;
  final Widget child;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.35)
            : const Color(0xFFF0F3FF).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF004AC6)),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

class _RoleHistoryTable extends StatelessWidget {
  const _RoleHistoryTable({
    required this.rows,
    required this.isDark,
    required this.scheme,
  });

  final List<_RoleHistoryRow> rows;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.4)
                : const Color(0xFFDEE8FF).withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Expanded(flex: 5, child: _th(l10n.roleHistory, scheme)),
                Expanded(flex: 4, child: _th(l10n.period, scheme)),
                Expanded(flex: 3, child: _th(l10n.type, scheme)),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.3),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].role.mock(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      rows[i].period,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: rows[i].highlight
                                ? const Color(0xFF004AC6).withValues(alpha: 0.1)
                                : scheme.onSurfaceVariant.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            rows[i].type.mock(context),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: rows[i].highlight
                                  ? const Color(0xFF004AC6)
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _th(String text, ColorScheme scheme) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w700,
        color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.doc,
    required this.scheme,
    required this.isDark,
    required this.onDownload,
  });

  final _DocItem doc;
  final ColorScheme scheme;
  final bool isDark;
  final VoidCallback onDownload;

  (Color, Color) get _colors => switch (doc.tone) {
        _DocTone.error => (
            AppColors.danger.withValues(alpha: 0.12),
            AppColors.danger,
          ),
        _DocTone.secondary => (
            const Color(0xFFD5E3FC).withValues(alpha: 0.5),
            const Color(0xFF515F74),
          ),
        _DocTone.primary => (
            const Color(0xFFDBE1FF).withValues(alpha: 0.6),
            const Color(0xFF004AC6),
          ),
        _DocTone.muted => (
            const Color(0xFFD8E3FB),
            const Color(0xFF515F74),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.$1,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(doc.icon, color: colors.$2, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.name.mock(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  doc.meta.mock(context),
                  style: TextStyle(
                    fontSize: 10,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDownload,
            icon: Icon(
              Icons.download_rounded,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
