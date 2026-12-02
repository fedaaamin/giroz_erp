import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/replacement_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/returns_page.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_task_kind_matcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class VisitTaskRow extends StatelessWidget {
  const VisitTaskRow({
    super.key,
    required this.task,
    required this.l10n,
    required this.onAttach,
  });

  final VisitTask task;
  final TrackerL10n l10n;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    final isReplacement = TrackerTaskKindMatcher.isReplacementTask(
      id: task.id,
      title: task.title,
    );
    final isReturn = TrackerTaskKindMatcher.isReturnTask(
      id: task.id,
      title: task.title,
    );
    if (isReplacement || isReturn) {
      final Widget page = isReplacement
          ? const ReplacementPage()
          : const ReturnsPage();
      final icon = isReplacement
          ? Icons.swap_horiz
          : Icons.assignment_return_outlined;
      final hint = isReplacement ? l10n.replacement : l10n.returns;
      return ListTile(
        leading: Icon(
          task.done ? Icons.check_circle : icon,
          color: task.done ? TrackerColors.primary : TrackerColors.textMuted,
        ),
        title: Text(
          task.titleOf(l10n.isAr),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          hint,
          style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
        ),
        trailing: Checkbox(
          value: task.done,
          onChanged: (_) =>
              context.read<TrackerSessionCubit>().toggleTask(task.id),
          activeColor: TrackerColors.primary,
        ),
        onTap: () => TrackerNavigator.push(context, page),
      );
    }
    if (task.kind == VisitTaskKind.photo || task.kind == VisitTaskKind.file) {
      return ListTile(
        leading: Icon(
          task.done
              ? Icons.check_circle
              : (task.kind == VisitTaskKind.photo
                    ? Icons.photo_camera
                    : Icons.upload_file_outlined),
          color: task.done ? TrackerColors.primary : TrackerColors.textMuted,
        ),
        title: Text(
          task.titleOf(l10n.isAr),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          task.done
              ? (task.attachmentName ??
                    (task.kind == VisitTaskKind.photo
                        ? l10n.photoAttached
                        : l10n.fileAttached))
              : (task.kind == VisitTaskKind.photo
                    ? l10n.takePhoto
                    : l10n.uploadFile),
          style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
        ),
        onTap: onAttach,
      );
    }
    return CheckboxListTile(
      value: task.done,
      onChanged: (_) => context.read<TrackerSessionCubit>().toggleTask(task.id),
      secondary: Icon(
        task.kind == VisitTaskKind.shelf
            ? Icons.inventory_2_outlined
            : Icons.task_alt_outlined,
        color: task.done ? TrackerColors.primary : TrackerColors.textMuted,
      ),
      title: Text(
        task.titleOf(l10n.isAr),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: TrackerColors.primary,
    );
  }
}
