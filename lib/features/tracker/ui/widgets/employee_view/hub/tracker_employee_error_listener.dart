import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_fail_dialog.dart';

/// Shows a dialog whenever the session cubit reports a new failure.
///
/// The cubit never throws, so every screen relies on this one listener.
class TrackerEmployeeErrorListener extends StatelessWidget {
  const TrackerEmployeeErrorListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrackerSessionCubit, TrackerSessionState>(
      listenWhen: (previous, current) =>
          current.error != null && previous.error != current.error,
      listener: (context, state) => TrackerFailDialog.show(
        context,
        message: state.error!,
        l10n: TrackerL10n.of(context),
      ),
      child: child,
    );
  }
}
