import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/utils/list_view_state.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/delivery/delivery_details/delivery_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveryDetailsPage extends StatelessWidget {
  const DeliveryDetailsPage({
    super.key,
    required this.deliveryId,
    this.onHome,
  });

  final String deliveryId;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, state) {
        final matches = state.items.where((e) => e.id == deliveryId);
        final delivery = matches.isEmpty ? null : matches.first;
        if (delivery == null) {
          return AppScaffoldBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.deliveryDetails),
                backgroundColor: Colors.transparent,
              ),
              body: Center(child: Text(l10n.noResults)),
            ),
          );
        }

        return DeliveryDetailsView(
          key: ValueKey('${delivery.id}_${delivery.status}'),
          delivery: delivery,
          onHome: onHome,
        );
      },
    );
  }
}
