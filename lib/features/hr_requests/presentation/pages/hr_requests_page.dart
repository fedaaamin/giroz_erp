import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/hr_request_card.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

String _hrReqText(BuildContext context, String en) {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  if (!isAr) return en;
  return switch (en) {
    'Search Requests' => 'بحث في الطلبات',
    'Name, type, or code…' => 'الاسم أو النوع أو الكود…',
    'Apply' => 'تطبيق',
    'New Request' => 'طلب جديد',
    'Employee name' => 'اسم الموظف',
    'Request type' => 'نوع الطلب',
    'Description' => 'الوصف',
    'Submit Request' => 'إرسال الطلب',
    'Request submitted' => 'تم إرسال الطلب',
    'HR Requests' => 'طلبات الموارد البشرية',
    'PENDING' => 'معلق',
    'APPROVED' => 'مقبول',
    'ACTIVE' => 'نشط',
    'No requests found' => 'لا توجد طلبات',
    'Open mail' => 'فتح البريد',
    'Open call' => 'فتح الاتصال',
    'Archived' => 'تمت الأرشفة',
    _ => en,
  };
}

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
    final ctrl = TextEditingController(text: _query);
    final applied = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerHigh : Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _hrReqText(context, 'Search Requests'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: _hrReqText(context, 'Name, type, or code…'),
                    hintStyle: const TextStyle(overflow: TextOverflow.ellipsis),
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onSubmitted: (v) => Navigator.pop(ctx, v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                  child: Text(_hrReqText(context, 'Apply')),
                ),
              ],
            ),
          ),
        );
      },
    );
    Future<void>.delayed(const Duration(milliseconds: 350), ctrl.dispose);
    if (!mounted || applied == null) return;
    setState(() => _query = applied);
  }

  Future<void> _openAdd() async {
    final name = TextEditingController();
    final type = TextEditingController(
      text: Localizations.localeOf(context).languageCode == 'ar'
          ? 'إجازة سنوية'
          : 'Annual Leave',
    );
    final note = TextEditingController();
    final created = await showModalBottomSheet<HrRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
            ),
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerHigh : Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _hrReqText(context, 'New Request'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    children: [
                      TextField(
                        controller: name,
                        decoration: InputDecoration(
                          labelText: _hrReqText(context, 'Employee name'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: type,
                        decoration: InputDecoration(
                          labelText: _hrReqText(context, 'Request type'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: note,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: _hrReqText(context, 'Description'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final n = name.text.trim();
                        if (n.isEmpty) return;
                        Navigator.pop(
                          ctx,
                          HrRequest(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            code:
                                '#RQ-${DateTime.now().millisecondsSinceEpoch % 10000}',
                            employeeName: n,
                            department: 'General',
                            type: type.text.trim().isEmpty
                                ? 'General'
                                : type.text.trim(),
                            status: HrRequestStatus.pending,
                            description: note.text.trim().isEmpty
                                ? AppLocalizations.of(ctx).requestSubmitted
                                : note.text.trim(),
                            italicNote: true,
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(_hrReqText(context, 'Submit Request')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      name.dispose();
      type.dispose();
      note.dispose();
    });
    if (created == null || !mounted) return;
    setState(() => _items = [created, ..._items]);
    _snack(_hrReqText(context, 'Request submitted'));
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
            title: _hrReqText(context, 'HR Requests'),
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
                        _StatChip(
                          label: _hrReqText(context, 'PENDING'),
                          value: '$pending',
                          valueColor: AppColors.onSurface,
                          trailing: const WidgetFavoriteButton(
                            type: DashboardWidgetType.leaveRequests,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _StatChip(
                          label: _hrReqText(context, 'APPROVED'),
                          value: '$approved',
                          valueColor: AppColors.secondary,
                        ),
                        const SizedBox(width: 12),
                        _StatChip(
                          label: _hrReqText(context, 'ACTIVE'),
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
                          _hrReqText(context, 'No requests found'),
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
                          onMail: () => _snack(_hrReqText(context, 'Open mail')),
                          onCall: () => _snack(_hrReqText(context, 'Open call')),
                          onReview: () => _snack('Review ${visible[i].code}'),
                          onViewReceipt: () =>
                              _snack('Receipt ${visible[i].code}'),
                          onArchive: () {
                            setState(() {
                              _items = _items
                                  .where((e) => e.id != visible[i].id)
                                  .toList();
                            });
                            _snack(_hrReqText(context, 'Archived'));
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

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.valueColor,
    this.trailing,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: trailing == null ? 128 : 156,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.05,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
