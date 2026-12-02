import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_state.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_fail_dialog.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

/// Bottom sheet: pick a Bluetooth thermal printer and print one document.
class TrackerBluetoothPrintSheet extends StatelessWidget {
  const TrackerBluetoothPrintSheet({super.key, required this.document});

  final FieldDocument document;

  static Future<void> show(BuildContext context, FieldDocument document) {
    final printingCubit = context.read<TrackerPrintingCubit>()..loadPrinters();
    final messenger = ScaffoldMessenger.of(context);
    final sentMessage = TrackerL10n.of(context).sentToThermalPrinter;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => BlocProvider.value(
        value: printingCubit,
        child: BlocListener<TrackerPrintingCubit, TrackerPrintingState>(
          listener: (listenerContext, state) =>
              _handleState(listenerContext, state, messenger, sentMessage),
          child: TrackerBluetoothPrintSheet(document: document),
        ),
      ),
    );
  }

  static void _handleState(
    BuildContext context,
    TrackerPrintingState state,
    ScaffoldMessengerState messenger,
    String sentMessage,
  ) {
    if (state.printed) {
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(sentMessage)));
      return;
    }
    final message = state.errorMessage;
    if (message == null) return;
    TrackerFailDialog.show(
      context,
      message: message,
      l10n: TrackerL10n.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final state = context.watch<TrackerPrintingCubit>().state;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.btThermalPrint,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 8),
          for (final printer in state.printers)
            ListTile(
              leading: Icon(
                printer.connected ? Icons.bluetooth_connected : Icons.bluetooth,
                color: printer.connected
                    ? TrackerColors.success
                    : TrackerColors.textMuted,
              ),
              title: Text(
                printer.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                printer.connected ? l10n.printerConnected : l10n.tapToConnect,
              ),
              onTap: () => context.read<TrackerPrintingCubit>().connectPrinter(
                printer.id,
              ),
            ),
          TrackerPrimaryButton(
            label: l10n.print,
            icon: Icons.print,
            loading: state.busy,
            onPressed: () => context.read<TrackerPrintingCubit>().printDocument(
              document.uuid,
            ),
          ),
        ],
      ),
    );
  }
}
