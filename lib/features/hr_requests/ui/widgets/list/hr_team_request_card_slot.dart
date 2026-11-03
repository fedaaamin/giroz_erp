import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/ui/screens/hr_request_details_page.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card.dart';

class HrTeamRequestCardSlot extends StatelessWidget {
  const HrTeamRequestCardSlot({
    super.key,
    required this.request,
  });

  final EmployeeRequest request;

  @override
  Widget build(BuildContext context) {
    final card = RequestMapper.toCard(m: request);

    void snack(String msg) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );
    }

    void openDetails() {
      Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => HrRequestDetailsPage(
            request: request,
            employeeName: request.employeeName,
          ),
        ),
      );
    }

    return HrRequestCard(
      request: card,
      onReview: openDetails,
      onViewReceipt: openDetails,
      onArchive: () {
        context.read<TeamRequestsCubit>().archiveLocal(request.id);
        snack(hrReqText(context, 'Archived'));
      },
    );
  }
}
