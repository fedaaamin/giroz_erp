import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_create_request.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/add_return_sheet_state.dart';

Future<CreateSalesReturnRequest?> showAddReturnSheet(BuildContext context) {
  final cubit = context.read<ReturnsCubit>();
  return showModalBottomSheet<CreateSalesReturnRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const AddReturnSheet(),
    ),
  );
}

class AddReturnSheet extends StatefulWidget {
  const AddReturnSheet({super.key});

  @override
  State<AddReturnSheet> createState() => AddReturnSheetState();
}
