import 'package:flutter/material.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

class DashboardCompaniesDialog extends StatelessWidget {
  const DashboardCompaniesDialog({
    super.key,
    required this.companies,
    required this.onSelected,
  });

  final List<CompanyOption> companies;
  final ValueChanged<CompanyOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Companies'),
      content: SizedBox(
        width: double.maxFinite,
        child: companies.isEmpty
            ? const Text('No companies')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: companies.length,
                itemBuilder: (context, index) {
                  final company = companies[index];
                  return ListTile(
                    title: Text(
                      company.text.isEmpty ? company.value : company.text,
                    ),
                    trailing: company.selected
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => onSelected(company),
                  );
                },
              ),
      ),
    );
  }
}
