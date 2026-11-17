import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/ui/screens/hr_request_details_page.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/create/show_create_request_sheet.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_category_toggle.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_fab.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/my_requests_view_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyRequestsView extends StatefulWidget {
  const MyRequestsView({
    super.key,
    required this.employeeName,
    this.category = HrRequestCategory.leave,
    this.onHome,
    this.onAvatar,
    this.showAppBar = true,
  });

  final String employeeName;
  final HrRequestCategory category;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final bool showAppBar;

  @override
  State<MyRequestsView> createState() => _MyRequestsViewState();
}

class _MyRequestsViewState extends State<MyRequestsView> {
  HrRequestCategory _localCategory = HrRequestCategory.leave;

  HrRequestCategory get _category =>
      widget.showAppBar ? _localCategory : widget.category;

  @override
  void didUpdateWidget(covariant MyRequestsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showAppBar) return;
    if (oldWidget.category == widget.category) return;
    _clearStaleTypeFilter();
  }

  void _onCategoryChanged(HrRequestCategory next) {
    setState(() => _localCategory = next);
    _clearStaleTypeFilter();
  }

  void _clearStaleTypeFilter() {
    final cubit = context.read<MyRequestsCubit>();
    final selectedId = cubit.state.filterRequestTypeId;
    if (selectedId == null) return;
    final leaveIds = leaveTypeIdsFrom(cubit.state.requestTypes);
    final allowed = typesForCategory(
      types: cubit.state.requestTypes,
      category: _category,
      leaveTypeIds: leaveIds,
    ).any((type) => type.id == selectedId);
    if (allowed) return;
    cubit.applyFilters(
      fromDate: cubit.state.fromDate,
      statusId: cubit.state.filterStatusId,
      clearRequestType: true,
    );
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

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    await cubit.loadRequestTypes(force: true);
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;

    final allTypes = List<RequestTypeInfo>.from(cubit.state.requestTypes);
    final leaveIds = leaveTypeIdsFrom(allTypes);
    var types = typesForCategory(
      types: allTypes,
      category: _category,
      leaveTypeIds: leaveIds,
    );
    if (types.isEmpty) types = allTypes;
    if (types.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.state.errorMessage ??
                'Request types empty. Check /api/requests/types',
          ),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () => cubit.loadRequestTypes(force: true),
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
        backgroundColor: err == null
            ? null
            : Theme.of(context).colorScheme.error,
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
        if (widget.showAppBar)
          MyRequestsViewAppBar(
            title: l10n.myRequestsTitle,
            onHome: widget.onHome,
            onAvatar: widget.onAvatar,
            onAdd: _openAdd,
          ),
        if (widget.showAppBar)
          HrRequestsCategoryToggle(
            value: _localCategory,
            onChanged: _onCategoryChanged,
          ),
        Expanded(
          child: Stack(
            children: [
              MyRequestsListBody(
                category: _category,
                onOpenDetails: _openDetails,
              ),
              MyRequestsFab(onPressed: _openAdd),
            ],
          ),
        ),
      ],
    );
  }
}
