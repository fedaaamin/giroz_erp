import 'package:flutter/material.dart';

class AppModuleNavTab {
  const AppModuleNavTab({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final int id;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
