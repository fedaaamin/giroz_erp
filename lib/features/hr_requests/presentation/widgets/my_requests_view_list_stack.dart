import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/my_requests_list_body.dart';

class MyRequestsViewListStack extends StatelessWidget {
  const MyRequestsViewListStack({
    super.key,
    required this.searchCtrl,
    required this.fieldDeco,
    required this.onOpenAdd,
    required this.onOpenDetails,
    required this.onOpenEdit,
    required this.onConfirmDelete,
  });

  final TextEditingController searchCtrl;
  final InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco;
  final VoidCallback onOpenAdd;
  final void Function(EmployeeRequest item) onOpenDetails;
  final void Function(EmployeeRequest item) onOpenEdit;
  final void Function(EmployeeRequest item) onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Stack(
        children: [
          MyRequestsListBody(
            searchCtrl: searchCtrl,
            fieldDeco: fieldDeco,
            onOpenDetails: onOpenDetails,
            onOpenEdit: onOpenEdit,
            onConfirmDelete: onConfirmDelete,
          ),
          MyRequestsFab(onPressed: onOpenAdd),
        ],
      ),
    );
  }
}
