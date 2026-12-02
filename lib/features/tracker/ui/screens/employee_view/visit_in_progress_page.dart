import 'package:flutter/services.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/tracker_task_change_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/cart_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/collection_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/replacement_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/returns_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/visit_task_row.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';
import 'package:image_picker/image_picker.dart';

class VisitInProgressPage extends StatefulWidget {
  const VisitInProgressPage({super.key, required this.customerId});

  final String customerId;

  @override
  State<VisitInProgressPage> createState() => _VisitInProgressPageState();
}

class _VisitInProgressPageState extends State<VisitInProgressPage> {
  bool _busy = false;

  Future<void> _attach(VisitTask task, {required bool camera}) async {
    String name = camera ? 'photo.jpg' : 'file.bin';
    try {
      final file = await ImagePicker().pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 70,
      );
      if (file != null) name = file.name;
    } on PlatformException catch (error) {
      debugPrint('Attachment pick failed: ${error.message}');
    }
    if (!mounted) return;
    await context.read<TrackerSessionCubit>().completeTask(
      task.id,
      attachmentName: name,
    );
  }

  Future<void> _checkOut(TrackerL10n l10n) async {
    setState(() => _busy = true);
    final cubit = context.read<TrackerSessionCubit>();
    await cubit.checkOut();
    if (!mounted) return;
    setState(() => _busy = false);
    if (cubit.state.error != null) return;
    TrackerNavigator.goToTab(context, TrackerTabId.route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    if (master == null) return const SizedBox.shrink();
    final c = master.customerOrNull(widget.customerId);
    if (c == null) return const SizedBox.shrink();
    final visit = session.activeVisit;
    final openHere = visit != null && visit.customerId == c.id && visit.isOpen;
    if (!openHere) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          TrackerNavigator.goToTab(context, TrackerTabId.route);
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return TrackerTaskChangeListener(
      onChanged: () => context.read<TrackerSessionCubit>().refreshActiveVisit(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.arrow_forward,
                        color: TrackerColors.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        c.label(l10n.isAr),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: TrackerColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    Text(
                      c.address,
                      style: TextStyle(
                        color: TrackerColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TrackerCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                visit.tasks.isEmpty
                                    ? Icons.route_outlined
                                    : Icons.checklist,
                                color: TrackerColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                visit.tasks.isEmpty ? l10n.onRoute : l10n.tasks,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          if (visit.tasks.isEmpty)
                            Text(
                              l10n.routeOnlyVisitHint,
                              style: TextStyle(
                                fontSize: 13,
                                color: TrackerColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else
                            for (final t in visit.tasks)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Material(
                                  color: TrackerColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: TrackerColors.border,
                                    ),
                                  ),
                                  child: VisitTaskRow(
                                    task: t,
                                    l10n: l10n,
                                    onAttach: () => _attach(
                                      t,
                                      camera: t.kind == VisitTaskKind.photo,
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TrackerPrimaryButton(
                      label: l10n.startNewInvoice,
                      icon: Icons.receipt_long,
                      onPressed: () =>
                          TrackerNavigator.push(context, const CartPage()),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => TrackerNavigator.push(
                              context,
                              const CollectionPage(),
                            ),
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: Text(
                              l10n.collection,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => TrackerNavigator.push(
                              context,
                              const ReplacementPage(),
                            ),
                            icon: const Icon(Icons.swap_horiz, size: 18),
                            label: Text(
                              l10n.replacement,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          TrackerNavigator.push(context, const ReturnsPage()),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: Text(l10n.returns),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: TrackerColors.fill,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        if (_busy) return;
                        _checkOut(l10n);
                      },
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.checkOut),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
