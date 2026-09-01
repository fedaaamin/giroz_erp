import 'package:flutter/material.dart';

/// UI-only ticket mock for CRM tickets catalog.
class CrmTicket {
  const CrmTicket({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.customer,
    required this.icon,
    this.isErrorAccent = false,
  });

  final String id;
  final String title;
  final String description;
  final String status;
  final String customer;
  final IconData icon;
  final bool isErrorAccent;

  CrmTicket copyWith({
    String? title,
    String? description,
    String? status,
    String? customer,
    IconData? icon,
    bool? isErrorAccent,
  }) {
    return CrmTicket(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      customer: customer ?? this.customer,
      icon: icon ?? this.icon,
      isErrorAccent: isErrorAccent ?? this.isErrorAccent,
    );
  }
}

class CrmTicketDraft {
  const CrmTicketDraft({
    required this.title,
    required this.description,
    required this.status,
    required this.customer,
    required this.icon,
    required this.isErrorAccent,
  });

  final String title;
  final String description;
  final String status;
  final String customer;
  final IconData icon;
  final bool isErrorAccent;
}
