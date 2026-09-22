import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/mixins/employee_details_page_actions.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_body.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeDetailsPage extends StatefulWidget {
  const EmployeeDetailsPage({super.key, required this.employee});

  final Employee employee;

  @override
  State<EmployeeDetailsPage> createState() => _EmployeeDetailsPageState();
}

class _EmployeeDetailsPageState extends State<EmployeeDetailsPage>
    with EmployeeDetailsPageActions {
  late Employee _employee;
  late DateTime _dob;
  late String _address;
  late String _location;
  late List<HrDocItem> _documents;
  Uint8List? _avatarBytes;
  bool _busy = false;

  @override
  Employee get employee => _employee;

  @override
  set employee(Employee value) => _employee = value;

  @override
  DateTime get dob => _dob;

  @override
  set dob(DateTime value) => _dob = value;

  @override
  String get address => _address;

  @override
  set address(String value) => _address = value;

  @override
  String get location => _location;

  @override
  List<HrDocItem> get documents => _documents;

  @override
  set documents(List<HrDocItem> value) => _documents = value;

  @override
  Uint8List? get avatarBytes => _avatarBytes;

  @override
  set avatarBytes(Uint8List? value) => _avatarBytes = value;

  @override
  bool get busy => _busy;

  @override
  set busy(bool value) => _busy = value;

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
                  onEditPhoto: editPhoto,
                  onMessage: message,
                  onExportCv: exportCv,
                  onEditPersonal: editPersonal,
                  onUploadDoc: uploadDoc,
                  onDownloadDoc: downloadDoc,
                  onOpenLeave: openLeave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
