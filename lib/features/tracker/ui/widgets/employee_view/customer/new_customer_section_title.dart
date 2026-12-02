import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

/// Heading above a group of fields on the new-customer form.
class NewCustomerSectionTitle extends StatelessWidget {
  const NewCustomerSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 15,
          color: TrackerColors.text,
        ),
      ),
    );
  }
}
