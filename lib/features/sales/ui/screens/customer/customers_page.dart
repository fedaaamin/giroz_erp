import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/customers_page_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      builder: (context, claims) {
        final canCreate = SalesClaimAccess.canCreateCustomer(claims);
        final canList = SalesClaimAccess.canListCustomers(claims);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: canCreate
              ? FloatingActionButton(
                  heroTag: null,
                  onPressed: () async {
                    final created = await showCreateCustomerDialog(context);
                    if (created == null || !context.mounted) return;
                    context.read<CustomersCubit>().prepend(
                          QuotationLookupOption(
                            id: created.id,
                            name: created.name,
                          ),
                        );
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.createNewCustomer)),
                      );
                  },
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.add, size: 28),
                )
              : null,
          body: canList
              ? const CustomersPageBody()
              : Center(child: Text(l10n.noResults)),
        );
      },
    );
  }
}
