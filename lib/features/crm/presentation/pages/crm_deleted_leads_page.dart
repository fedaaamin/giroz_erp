import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/deleted/crm_deleted_leads_body.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';

class CrmDeletedLeadsPage extends StatefulWidget {
  const CrmDeletedLeadsPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  State<CrmDeletedLeadsPage> createState() => _CrmDeletedLeadsPageState();
}

class _CrmDeletedLeadsPageState extends State<CrmDeletedLeadsPage>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CrmCubit>().ensureDeletedLeadsSeeded();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<DeletedLead> _filtered(List<DeletedLead> source) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source
        .where(
          (r) =>
              r.name.toLowerCase().contains(q) ||
              r.company.toLowerCase().contains(q) ||
              r.code.toLowerCase().contains(q) ||
              r.deletionReason.toLowerCase().contains(q) ||
              r.assignedTo.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      appBar: CrmModuleAppBar(onHome: widget.onHome),
      body: CrmDeletedLeadsBody(
        searchController: _search,
        searchFocus: _searchFocus,
        query: _query,
        onQueryChanged: (value) => setState(() => _query = value),
        onClearQuery: () {
          _search.clear();
          setState(() => _query = '');
        },
        filter: _filtered,
      ),
    );
  }
}
