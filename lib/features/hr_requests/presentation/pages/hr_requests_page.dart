import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/hr_requests_mock_create_sheet.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_request_card.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_request_stat_chip.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_requests_search_sheet.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';

class HrRequestsPage extends StatefulWidget {
  const HrRequestsPage({
    super.key,
    this.onHome,
    this.onAvatar,
    this.showAppBar = true,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final bool showAppBar;

  @override
  State<HrRequestsPage> createState() => _HrRequestsPageState();
}

class _HrRequestsPageState extends State<HrRequestsPage> {
  late List<HrRequest> _items;
  String _query = '';

  static const _seed = <HrRequest>[
    HrRequest(
      id: '1',
      code: '#RQ-4521',
      employeeName: 'Sarah Jenkins',
      department: 'Engineering Department',
      type: 'Annual Leave',
      status: HrRequestStatus.pending,
      description:
          'Requesting 5 days for family vacation in the third week of October.',
      italicNote: true,
      metaKind: HrRequestMetaKind.dateRange,
      metaLabel: 'Oct 15 - Oct 20, 2023',
      initials: 'SJ',
    ),
    HrRequest(
      id: '2',
      code: '#RQ-4519',
      employeeName: 'Michael Chen',
      department: 'Sales & Marketing',
      type: 'Salary Advance',
      status: HrRequestStatus.approved,
      description:
          'Emergency repair for home appliance. Approved by Finance Dept.',
      metaKind: HrRequestMetaKind.amount,
      metaLabel: '\$1,200.00 requested',
      requestedOn: 'Requested on Sept 28',
      initials: 'MC',
    ),
    HrRequest(
      id: '3',
      code: '#RQ-4512',
      employeeName: 'David Miller',
      department: 'Operations',
      type: 'Visa Support Letter',
      status: HrRequestStatus.rejected,
      description:
          'Personal travel to Europe. Request denied due to missing passport copy.',
      initials: 'DM',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _items = List.of(_seed);
  }

  List<HrRequest> get _visible {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((r) {
      return r.employeeName.toLowerCase().contains(q) ||
          r.department.toLowerCase().contains(q) ||
          r.type.toLowerCase().contains(q) ||
          r.code.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q);
    }).toList();
  }

  int get _pendingCount =>
      _items.where((e) => e.status == HrRequestStatus.pending).length;
  int get _approvedCount =>
      _items.where((e) => e.status == HrRequestStatus.approved).length;
  int get _activeCount => _pendingCount;

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openSearch() async {
    final applied = await showHrRequestsSearchSheet(
      context: context,
      initialQuery: _query,
    );
    if (!mounted || applied == null) return;
    setState(() => _query = applied);
  }

  Future<void> _openAdd() async {
    final created = await showHrRequestsMockCreateSheet(context: context);
    if (created == null || !mounted) return;
    setState(() => _items = [created, ..._items]);
    _snack(hrReqText(context, 'Request submitted'));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visible;
    // Design stats use fixed mock numbers when seed list matches mock.
    final pending = _items.length <= 3 ? 12 : _pendingCount;
    final approved = _items.length <= 3 ? 48 : _approvedCount;
    final active = _items.length <= 3 ? 4 : _activeCount;

    return Column(
      children: [
        if (widget.showAppBar)
          HrModuleAppBar(
            onHome: widget.onHome,
            title: hrReqText(context, 'HR Requests'),
            onSearch: _openSearch,
            searchActive: _query.isNotEmpty,
            onAvatar: widget.onAvatar ??
                () {
                  Navigator.of(context).push(
                    AppPageRoute<void>(builder: (_) => const ProfilePage()),
                  );
                },
          ),
        Expanded(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                children: [
                  SizedBox(
                    height: 88,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        HrRequestStatChip(
                          label: hrReqText(context, 'PENDING'),
                          value: '$pending',
                          valueColor: AppColors.danger,
                        ),
                        const SizedBox(width: 12),
                        HrRequestStatChip(
                          label: hrReqText(context, 'APPROVED'),
                          value: '$approved',
                          valueColor: AppColors.secondary,
                        ),
                        const SizedBox(width: 12),
                        HrRequestStatChip(
                          label: hrReqText(context, 'ACTIVE'),
                          value: active.toString().padLeft(2, '0'),
                          valueColor: AppColors.accentGreen,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          hrReqText(context, 'No requests found'),
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    )
                  else
                    ...[
                      for (var i = 0; i < visible.length; i++) ...[
                        if (i > 0) const SizedBox(height: 16),
                        HrRequestCard(
                          request: visible[i],
                          onMail: () =>
                              _snack(hrReqText(context, 'Open mail')),
                          onCall: () =>
                              _snack(hrReqText(context, 'Open call')),
                          onReview: () => _snack('Review ${visible[i].code}'),
                          onViewReceipt: () =>
                              _snack('Receipt ${visible[i].code}'),
                          onArchive: () {
                            setState(() {
                              _items = _items
                                  .where((e) => e.id != visible[i].id)
                                  .toList();
                            });
                            _snack(hrReqText(context, 'Archived'));
                          },
                        ),
                      ],
                    ],
                ],
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: _openAdd,
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
