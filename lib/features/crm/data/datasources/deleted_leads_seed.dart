import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';

List<DeletedLead> deletedLeadsSeed({DateTime? now}) {
  final clock = now ?? DateTime.now();
  return [
    DeletedLead(
      id: 'dl1',
      name: 'Nour Hassan',
      company: 'Giroz Website',
      code: 'QTN-2024-045',
      deletionReason: 'High Price',
      deletedAt: clock.subtract(const Duration(hours: 5)),
      assignedTo: 'Sarah Jenkins',
      value: 18500,
      email: 'nour@giroz.dev',
      phone: '+20 100 111 2233',
      source: 'Website',
    ),
    DeletedLead(
      id: 'dl2',
      name: 'Omar Khaled',
      company: 'Zenith Corp',
      code: 'QTN-2024-061',
      deletionReason: 'Competitor',
      deletedAt: clock.subtract(const Duration(days: 1, hours: 3)),
      assignedTo: 'Ahmed Hassan',
      value: 42000,
      email: 'omar@zenith.io',
      phone: '+20 111 444 7788',
      source: 'Referral',
    ),
    DeletedLead(
      id: 'dl3',
      name: 'Layla Mansour',
      company: 'Horizon Retail',
      code: 'LD-2024-118',
      deletionReason: 'No Response',
      deletedAt: clock.subtract(const Duration(days: 3)),
      assignedTo: 'Omar Farouk',
      value: 9600,
      email: 'layla@horizon.eg',
      source: 'Cold Call',
    ),
    DeletedLead(
      id: 'dl4',
      name: 'Karim Nabil',
      company: 'Al Noor Trading',
      code: 'QTN-2023-992',
      deletionReason: 'Budget Constraints',
      deletedAt: clock.subtract(const Duration(days: 6, hours: 8)),
      assignedTo: 'Admin',
      value: 27500,
      email: 'karim@alnoor.com',
      source: 'Expo',
    ),
  ];
}
