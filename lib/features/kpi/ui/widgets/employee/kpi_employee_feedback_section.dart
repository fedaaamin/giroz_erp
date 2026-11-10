import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_detail_input_field.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_detail_readonly_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class KpiEmployeeFeedbackSection extends StatefulWidget {
  const KpiEmployeeFeedbackSection({
    super.key,
    required this.existingFeedback,
    required this.canSubmit,
    required this.isSaving,
    required this.onSubmit,
    required this.l10n,
  });

  final String? existingFeedback;
  final bool canSubmit;
  final bool isSaving;
  final ValueChanged<String> onSubmit;
  final AppLocalizations l10n;

  @override
  State<KpiEmployeeFeedbackSection> createState() =>
      _KpiEmployeeFeedbackSectionState();
}

class _KpiEmployeeFeedbackSectionState
    extends State<KpiEmployeeFeedbackSection> {
  late final TextEditingController _feedbackController;

  @override
  void initState() {
    super.initState();
    _feedbackController = TextEditingController(
      text: widget.existingFeedback ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant KpiEmployeeFeedbackSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.existingFeedback ?? '';
    if (oldWidget.existingFeedback != widget.existingFeedback &&
        _feedbackController.text != next) {
      _feedbackController.text = next;
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existingFeedback?.trim() ?? '';
    if (!widget.canSubmit && existing.isEmpty) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = widget.l10n.crmNavFeedback;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
          if (widget.canSubmit) ...[
            KpiDetailInputField(
              label: label,
              controller: _feedbackController,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: widget.isSaving
                  ? null
                  : () => widget.onSubmit(_feedbackController.text),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: widget.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.l10n.submit),
            ),
          ] else
            KpiDetailReadonlyField(
              label: label,
              value: existing,
              emptyLabel: widget.l10n.notAvailable,
              maxLines: 6,
            ),
        ],
      ),
    );
  }
}
