import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_option.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_slot.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/stages_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/stages_state.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage_config_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage_slot_editor_sheet.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Stage Configuration / Mapping page with unique status per stage slot.
class StagesConfigPage extends StatelessWidget {
  const StagesConfigPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StagesCubit>(),
      child: _StagesConfigView(onHome: onHome),
    );
  }
}

class _StagesConfigView extends StatefulWidget {
  const _StagesConfigView({this.onHome});

  final VoidCallback? onHome;

  @override
  State<_StagesConfigView> createState() => _StagesConfigViewState();
}

class _StagesConfigViewState extends State<_StagesConfigView>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openEditor({StageSlot? existing}) async {
    final cubit = context.read<StagesCubit>();
    final draft = await showModalBottomSheet<StageSlotDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StageSlotEditorSheet(initial: existing),
    );
    if (draft == null || !mounted) return;

    if (existing == null) {
      cubit.addSlot(
        titleEn: draft.titleEn,
        titleAr: draft.titleAr,
        hours: draft.hours,
        number: draft.number,
      );
    } else {
      cubit.updateSlotMeta(
        id: existing.id,
        titleEn: draft.titleEn,
        titleAr: draft.titleAr,
        hours: draft.hours,
        number: draft.number,
      );
    }
  }

  Future<void> _confirmDelete(StageSlot slot) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteStageTitle),
        content: Text(l10n.crmDeleteStageBody(slot.titleEn)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<StagesCubit>().removeSlot(slot.id);
  }

  void _onAssign(int index, StageOption? option) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<StagesCubit>();
    final ok = cubit.assignOption(index, option);
    if (!ok && mounted) {
      final status = cubit.state.lastConflictMessage;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              status == null
                  ? l10n.crmStageConfigInvalid
                  : l10n.crmStageDuplicateWarning(status),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      cubit.clearConflict();
    }
  }

  void _onSave() {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<StagesCubit>();
    final ok = cubit.save();
    final conflict = cubit.state.lastConflictMessage;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? l10n.crmStageConfigSaved
                : (conflict == 'empty'
                    ? l10n.crmStageEmptyMappings
                    : l10n.crmStageConfigInvalid),
          ),
          backgroundColor: ok
              ? AppColors.accentGreen
              : Theme.of(context).colorScheme.error,
        ),
      );
    if (!ok) cubit.clearConflict();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: FloatingActionButton(
          heroTag: 'crm-stages-fab',
          onPressed: () => _openEditor(),
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          elevation: 6,
          child: const Icon(Icons.add_rounded, size: 32),
        ),
      ),
      appBar: CrmModuleAppBar(onHome: widget.onHome),
      body: Column(
        children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Material(
                color: isDark ? scheme.surfaceContainerLow : Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: TextField(
                  controller: _search,
                  onChanged: context.read<StagesCubit>().setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.crmSearchStagesHint,
                    prefixIcon:
                        Icon(Icons.search_rounded, color: scheme.outline),
                    filled: true,
                    fillColor: Colors.transparent,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.secondary,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<StagesCubit, StagesState>(
                builder: (context, state) {
                  final cubit = context.read<StagesCubit>();
                  final items = state.visibleSlots;

                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.crmNoStagesFound,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, visibleIndex) {
                      final slot = items[visibleIndex];
                      final realIndex =
                          state.slots.indexWhere((s) => s.id == slot.id);

                      return StageConfigCard(
                        slot: slot,
                        hoursLabel: l10n.crmStageHours(slot.hours),
                        isTaken: (option) =>
                            cubit.isOptionTakenElsewhere(realIndex, option),
                        onEdit: () => _openEditor(existing: slot),
                        onDelete: () => _confirmDelete(slot),
                        onAssign: (option) => _onAssign(realIndex, option),
                      );
                    },
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: BlocBuilder<StagesCubit, StagesState>(
                  buildWhen: (p, n) => p.canSave != n.canSave || p.slots != n.slots,
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: state.canSave ? _onSave : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              scheme.outlineVariant.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          l10n.crmSaveStageConfig,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
