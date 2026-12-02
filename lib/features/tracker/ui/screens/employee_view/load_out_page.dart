import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class LoadOutPage extends StatefulWidget {
  const LoadOutPage({super.key});

  @override
  State<LoadOutPage> createState() => _LoadOutPageState();
}

class _LoadOutPageState extends State<LoadOutPage> {
  late List<LoadLine> _lines;
  bool _ready = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final load = context.read<TrackerSessionCubit>().state.master!.load;
      setState(() {
        _lines = [...load.lines];
        _ready = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final master = context.watch<TrackerSessionCubit>().state.master;
    if (!_ready || master == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isAr = l10n.isAr;
    return TrackerNestedScaffold(
      title: l10n.loadOut,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.lineByLine,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _lines.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TrackerCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        master
                                .productOrNull(_lines[i].productId)
                                ?.label(isAr) ??
                            _lines[i].productId,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${l10n.expected} ${AppFormat.qty(_lines[i].qtyExpected)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: TrackerColors.textMuted,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _lines[i] = _lines[i].copyWith(
                          qtyConfirmed: (_lines[i].qtyConfirmed - 1).clamp(
                            0,
                            9999,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.remove),
                    ),
                    Text(
                      AppFormat.qty(_lines[i].qtyConfirmed),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _lines[i] = _lines[i].copyWith(
                          qtyConfirmed: _lines[i].qtyConfirmed + 1,
                        ),
                      ),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => setState(
              () => _lines = [
                for (final l in _lines) l.copyWith(qtyConfirmed: l.qtyExpected),
              ],
            ),
            child: Text(l10n.confirmAll),
          ),
          const SizedBox(height: 8),
          TrackerPrimaryButton(
            label: l10n.loadConfirm,
            loading: _busy,
            icon: Icons.inventory,
            onPressed: () async {
              setState(() => _busy = true);
              final cubit = context.read<TrackerSessionCubit>();
              await cubit.confirmLoad(_lines);
              if (!mounted) return;
              setState(() => _busy = false);
              if (cubit.state.error == null && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
