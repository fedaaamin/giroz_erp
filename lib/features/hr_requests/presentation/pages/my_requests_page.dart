import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/presentation/pages/hr_request_details_page.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_sheet.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/my_requests_list_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final name = auth is AuthSuccess ? auth.user.displayName : '';

    return BlocProvider(
      key: const ValueKey('hr-my-requests-cubit'),
      create: (_) => sl<MyRequestsCubit>()..bootstrap(),
      child: _MyRequestsView(
        employeeName: name,
        onHome: onHome,
        onAvatar: onAvatar,
      ),
    );
  }
}

class _MyRequestsView extends StatefulWidget {
  const _MyRequestsView({
    required this.employeeName,
    this.onHome,
    this.onAvatar,
  });

  final String employeeName;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  State<_MyRequestsView> createState() => _MyRequestsViewState();
}

class _MyRequestsViewState extends State<_MyRequestsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openDetails(EmployeeRequest item) async {
    final cubit = context.read<MyRequestsCubit>();
    final id = item.id;
    EmployeeRequest detail = item;
    if (id != null) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      detail = await cubit.fetchDetail(id) ?? item;
      if (mounted) Navigator.of(context).pop();
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => HrRequestDetailsPage(
          request: detail,
          employeeName: widget.employeeName,
        ),
      ),
    );
  }

  Future<void> _openAdd() async {
    final cubit = context.read<MyRequestsCubit>();

    if (cubit.state.requestTypes.isEmpty) {
      await cubit.loadRequestTypes();
    }
    if (!mounted) return;

    final types = List<RequestTypeInfo>.from(cubit.state.requestTypes);
    if (types.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.state.errorMessage ??
                'Request types empty. Check /api/requests/types',
          ),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () => cubit.loadRequestTypes(),
          ),
        ),
      );
      return;
    }

    final draft = await showCreateRequestSheet(
      context: context,
      types: types,
      fieldDeco: _fieldDeco,
    );
    if (draft == null || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final err = await cubit.createRequest(
      requestType: draft.requestTypeId,
      fields: draft.fields,
    );
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Request submitted'),
        backgroundColor:
            err == null ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }

  Map<String, String> _initialFieldsFrom(EmployeeRequest r) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    final map = <String, String>{};
    final details = (r.requestDetails ?? '').trim();
    if (details.isNotEmpty) map['RequestDetails'] = details;
    if (r.startDate != null) {
      map['VacationStartDate'] = dateFmt.format(r.startDate!);
    }
    if (r.daysRequested != null) {
      map['VacationDays'] = '${r.daysRequested}';
      map['SickLeaveDays'] = '${r.daysRequested}';
    }
    if (r.loanAmount != null) map['LoanAmount'] = '${r.loanAmount}';
    if (r.monthlyRepaymentAmount != null) {
      map['LoanRepaymentAmount'] = '${r.monthlyRepaymentAmount}';
    }
    if (r.minutes != null) map['EarlyLateMinutes'] = '${r.minutes}';
    if (r.endDate != null) {
      map['ResignationDate'] = dateFmt.format(r.endDate!);
      map['ExternalTaskDate'] = dateFmt.format(r.endDate!);
    }
    return map;
  }

  Future<void> _openEdit(EmployeeRequest item) async {
    final cubit = context.read<MyRequestsCubit>();
    final id = item.id;
    if (id == null) return;

    if (cubit.state.requestTypes.isEmpty) {
      await cubit.loadRequestTypes();
    }
    if (!mounted) return;

    var detail = item;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    detail = await cubit.fetchDetail(id) ?? item;
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;

    final types = List<RequestTypeInfo>.from(cubit.state.requestTypes);
    final typeId = detail.requestType;
    if (types.isEmpty || typeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request type missing')),
      );
      return;
    }

    final draft = await showCreateRequestSheet(
      context: context,
      types: types,
      fieldDeco: _fieldDeco,
      initialTypeId: typeId,
      initialValues: _initialFieldsFrom(detail),
      lockType: true,
      title: AppLocalizations.of(context).editRequest,
    );
    if (draft == null || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final err = await cubit.updateRequest(id: id, fields: draft.fields);
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? AppLocalizations.of(context).changesSaved),
        backgroundColor:
            err == null ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _confirmDelete(EmployeeRequest item) async {
    final id = item.id;
    if (id == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.cancelRequestConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final cubit = context.read<MyRequestsCubit>();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final err = await cubit.cancelRequest(id);
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? l10n.requestCancelled),
        backgroundColor:
            err == null ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }

  InputDecoration _fieldDeco(ColorScheme scheme, bool isDark) {
    return InputDecoration(
      filled: true,
      fillColor: isDark
          ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : const Color(0xFFE7EEFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        BlocBuilder<MyRequestsCubit, MyRequestsState>(
          buildWhen: (p, n) =>
              p.filtersOpen != n.filtersOpen ||
              p.filtersActive != n.filtersActive,
          builder: (context, state) {
            return HrModuleAppBar(
              onHome: widget.onHome,
              title: l10n.myRequestsTitle,
              onAvatar: widget.onAvatar,
              onFilter: () => context.read<MyRequestsCubit>().toggleFilters(),
              filterActive: state.filtersOpen || state.filtersActive,
              onAdd: _openAdd,
            );
          },
        ),
        Expanded(
          child: Stack(
            children: [
              MyRequestsListBody(
                searchCtrl: _searchCtrl,
                fieldDeco: _fieldDeco,
                onOpenDetails: _openDetails,
                onOpenEdit: _openEdit,
                onConfirmDelete: _confirmDelete,
              ),
              MyRequestsFab(onPressed: _openAdd),
            ],
          ),
        ),
      ],
    );
  }
}
