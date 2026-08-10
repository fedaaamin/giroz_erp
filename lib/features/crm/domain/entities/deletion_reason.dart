import 'package:flutter/material.dart';

/// Catalog entry used when deleting / closing a lead as lost.
class DeletionReason {
  const DeletionReason({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isErrorAccent = false,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isErrorAccent;

  DeletionReason copyWith({
    String? title,
    String? description,
    IconData? icon,
    bool? isErrorAccent,
  }) {
    return DeletionReason(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isErrorAccent: isErrorAccent ?? this.isErrorAccent,
    );
  }
}
