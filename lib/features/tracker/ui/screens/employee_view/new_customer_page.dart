import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/customer/new_customer_form.dart';

/// Registers a new outlet (sent to the supervisor for approval).
class NewCustomerPage extends StatelessWidget {
  const NewCustomerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TrackerCustomersCubit>()..load(),
      child: const NewCustomerForm(),
    );
  }
}
