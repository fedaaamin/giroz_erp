import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';

import 'package:giroz_erp/features/hr_requests/ui/screens/hr_request_details_page.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card.dart';

class HrTeamRequestCardSlot extends StatelessWidget {
  const HrTeamRequestCardSlot({super.key, required this.request});

  final EmployeeRequest request;

  @override
  Widget build(BuildContext context) {
    final card = RequestMapper.toCard(m: request);

    void openDetails() {
      final cubit = context.read<TeamRequestsCubit>();
      Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: cubit,
            child: HrRequestDetailsPage(
              request: request,
              employeeName: request.employeeName,
              showReviewActions: true,
            ),
          ),
        ),
      );
    }

    return HrRequestCard(
      request: card,
      onReview: openDetails,
      onViewReceipt: openDetails,
    );
  }
}
