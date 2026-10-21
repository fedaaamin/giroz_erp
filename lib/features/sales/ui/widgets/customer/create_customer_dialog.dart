import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/created_customer.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_cubit.dart';

Future<CreatedCustomer?> showCreateCustomerDialog(BuildContext context) {
  return showDialog<CreatedCustomer>(
    context: context,
    builder: (dialogContext) {
      return BlocProvider(
        create: (_) => sl<CustomerCreateCubit>()..loadLookups(),
        child: const CreateCustomerDialog(),
      );
    },
  );
}

class CreateCustomerDialog extends StatefulWidget {
  const CreateCustomerDialog({super.key});

  @override
  State<CreateCustomerDialog> createState() => CreateCustomerDialogState();
}
