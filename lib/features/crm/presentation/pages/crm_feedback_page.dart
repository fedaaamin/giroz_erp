import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/feedback/crm_feedback_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/feedback/crm_feedback_editor_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/feedback/crm_feedback_models.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmFeedbackPage extends StatefulWidget {
  const CrmFeedbackPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  State<CrmFeedbackPage> createState() => _CrmFeedbackPageState();
}

class _CrmFeedbackPageState extends State<CrmFeedbackPage> {
  late List<CrmFeedbackItem> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      const CrmFeedbackItem(
        'f1',
        'Great follow-up',
        'Sales response time was excellent after the first demo.',
        5,
      ),
      const CrmFeedbackItem(
        'f2',
        'Pricing clarity',
        'Need clearer packaging of seats vs modules.',
        3,
      ),
    ];
  }

  Future<void> _addFeedback() async {
    final draft = await showModalBottomSheet<CrmFeedbackDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CrmFeedbackEditorSheet(),
    );
    if (draft == null || !mounted) return;
    setState(() {
      _items = [
        CrmFeedbackItem(
          'f${DateTime.now().millisecondsSinceEpoch}',
          draft.title,
          draft.body.isEmpty ? '—' : draft.body,
          4,
        ),
        ..._items,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CrmModuleAppBar(onHome: widget.onHome),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _addFeedback,
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.crmAddFeedback),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          return CrmFeedbackCard(item: _items[index]);
        },
      ),
    );
  }
}
