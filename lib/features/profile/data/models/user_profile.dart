import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.email,
    required this.phoneNumber,
    required this.nationalId,
    required this.jobTitle,
    required this.department,
    required this.position,
    required this.managerName,
    required this.contractType,
    required this.hiringDate,
    required this.startingDate,
    required this.contractExpiryDate,
    required this.basicSalary,
    required this.grossSalary,
    required this.netSalary,
    required this.annualVacationDays,
    required this.remainingVacationDays,
    required this.isActive,
    required this.isTerminated,
    required this.isSociallyInsured,
    required this.applyTaxes,
    required this.sickLeaveDaysTaken,
    required this.accountNumber,
    required this.bankName,
  });

  final String id;
  final String name;
  final String address;
  final String imageUrl;
  final String email;
  final String phoneNumber;
  final String nationalId;
  final String jobTitle;
  final String department;
  final String position;
  final String managerName;
  final String contractType;
  final DateTime? hiringDate;
  final DateTime? startingDate;
  final DateTime? contractExpiryDate;
  final double basicSalary;
  final double grossSalary;
  final double netSalary;
  final int annualVacationDays;
  final int remainingVacationDays;
  final bool isActive;
  final bool isTerminated;
  final bool isSociallyInsured;
  final bool applyTaxes;
  final int? sickLeaveDaysTaken;
  final String accountNumber;
  final String bankName;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: _firstText(json, const ['Id', 'id', 'EmployeeId', 'employeeId']),
      name: jsonText(jsonAt(json, 'Name')),
      address: jsonText(jsonAt(json, 'Address')),
      imageUrl: jsonText(jsonAt(json, 'ImageUrl')),
      email: jsonText(jsonAt(json, 'Email')),
      phoneNumber: jsonText(jsonAt(json, 'PhoneNumber')),
      nationalId: jsonText(jsonAt(json, 'NationalId')),
      jobTitle: _firstText(json, const ['JobTitle', 'jobTitle']),
      department: _firstText(json, const [
        'Department',
        'DepartmentName',
        'department',
        'departmentName',
      ]),
      position: _firstText(json, const ['Position', 'position', 'JobTitle']),
      managerName: jsonText(jsonAt(json, 'ManagerName')),
      contractType: jsonText(jsonAt(json, 'ContractType')),
      hiringDate: jsonDate(jsonAt(json, 'HiringDate')),
      startingDate: jsonDate(jsonAt(json, 'StartingDate')),
      contractExpiryDate: jsonDate(jsonAt(json, 'ContractExpiryDate')),
      basicSalary: jsonNumber(jsonAt(json, 'BasicSalary')),
      grossSalary: jsonNumber(jsonAt(json, 'GrossSalary')),
      netSalary: jsonNumber(jsonAt(json, 'NetSalary')),
      annualVacationDays: jsonInt(jsonAt(json, 'AnnualVacationDays')),
      remainingVacationDays: jsonInt(jsonAt(json, 'RemainingVacationDays')),
      isActive: jsonFlag(jsonAt(json, 'IsActive')),
      isTerminated: jsonFlag(jsonAt(json, 'IsTerminated')),
      isSociallyInsured: jsonFlag(jsonAt(json, 'IsSociallyInsured')),
      applyTaxes: jsonFlag(jsonAt(json, 'ApplyTaxes')),
      sickLeaveDaysTaken: _optionalInt(jsonAt(json, 'SickLeaveDaysTaken')),
      accountNumber: jsonText(jsonAt(json, 'AccountNumber')),
      bankName: jsonText(jsonAt(json, 'BankName')),
    );
  }

  UserProfile withPersonal({
    required String name,
    required String address,
    required String phoneNumber,
  }) {
    return UserProfile(
      id: id,
      name: name,
      address: address,
      imageUrl: imageUrl,
      email: email,
      phoneNumber: phoneNumber,
      nationalId: nationalId,
      jobTitle: jobTitle,
      department: department,
      position: position,
      managerName: managerName,
      contractType: contractType,
      hiringDate: hiringDate,
      startingDate: startingDate,
      contractExpiryDate: contractExpiryDate,
      basicSalary: basicSalary,
      grossSalary: grossSalary,
      netSalary: netSalary,
      annualVacationDays: annualVacationDays,
      remainingVacationDays: remainingVacationDays,
      isActive: isActive,
      isTerminated: isTerminated,
      isSociallyInsured: isSociallyInsured,
      applyTaxes: applyTaxes,
      sickLeaveDaysTaken: sickLeaveDaysTaken,
      accountNumber: accountNumber,
      bankName: bankName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        imageUrl,
        email,
        phoneNumber,
        nationalId,
        jobTitle,
        department,
        position,
        managerName,
        contractType,
        hiringDate,
        startingDate,
        contractExpiryDate,
        basicSalary,
        grossSalary,
        netSalary,
        annualVacationDays,
        remainingVacationDays,
        isActive,
        isTerminated,
        isSociallyInsured,
        applyTaxes,
        sickLeaveDaysTaken,
        accountNumber,
        bankName,
      ];
}

int? _optionalInt(Object? raw) {
  if (raw == null) return null;
  return jsonInt(raw);
}

String _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = jsonText(jsonAt(json, key));
    if (value.isNotEmpty) return value;
  }
  return '';
}
