import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_overlay.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_search_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';

class QuotationLookupDropdownState extends State<QuotationLookupDropdown> {
  final GlobalKey _fieldKey = GlobalKey();
  ScrollController _scrollController = ScrollController();
  OverlayEntry? _overlayEntry;
  late List<QuotationLookupOption> _items;
  late int _pageNumber;
  late bool _hasNextPage;
  bool _loadingMore = false;
  bool _loadScheduled = false;
  bool _open = false;
  double _fieldWidth = 280;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
    _scrollController.addListener(_onScrollOffset);
  }

  @override
  void didUpdateWidget(covariant QuotationLookupDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_open) {
      _syncFromWidget();
      return;
    }
    if (_items.isNotEmpty || widget.items.isEmpty) return;
    _syncFromWidget();
    _overlayEntry?.markNeedsBuild();
    _loadMoreIfStillAtEnd();
  }

  void _syncFromWidget() {
    _items = List<QuotationLookupOption>.from(widget.items);
    _pageNumber = widget.pageNumber;
    _hasNextPage = widget.hasNextPage;
  }

  @override
  void dispose() {
    _removeOverlay();
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScrollOffset() {
    if (!_open || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final filled = position.maxScrollExtent > 0;
    if (filled && position.extentAfter > 160) return;
    _onNearEnd();
  }

  void _onNearEnd() {
    if (_loadingMore || !_hasNextPage || _loadScheduled) return;
    _loadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadScheduled = false;
      if (!mounted || !_open) return;
      _loadMore();
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasNextPage) return;
    final requestedPage = _pageNumber + 1;
    setState(() => _loadingMore = true);
    _overlayEntry?.markNeedsBuild();
    try {
      final page = await widget.loadPage(requestedPage);
      if (!mounted) return;
      final added = _appendNewCustomers(page.items);
      _pageNumber = page.pageNumber > _pageNumber
          ? page.pageNumber
          : requestedPage;
      _hasNextPage = added > 0;
      _loadingMore = false;
      _notifyPageLoaded();
      _overlayEntry?.markNeedsBuild();
      setState(() {});
      if (_hasNextPage) _loadMoreIfStillAtEnd();
    } catch (_) {
      if (!mounted) return;
      _loadingMore = false;
      _overlayEntry?.markNeedsBuild();
      setState(() {});
    }
  }

  int _appendNewCustomers(List<QuotationLookupOption> pageItems) {
    final existingIds = {for (final item in _items) item.id};
    var added = 0;
    for (final item in pageItems) {
      if (!existingIds.add(item.id)) continue;
      _items.add(item);
      added++;
    }
    return added;
  }

  void _loadMoreIfStillAtEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_open || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final shortList = position.maxScrollExtent <= 0;
      if (!shortList && position.extentAfter > 160) return;
      _onNearEnd();
    });
  }

  void _notifyPageLoaded() {
    widget.onPageLoaded?.call(
      QuotationLookupDropdownResult(
        selected: QuotationLookupOption(
          id: widget.selectedId ?? '',
          name: widget.valueLabel ?? '',
        ),
        items: List<QuotationLookupOption>.from(_items),
        pageNumber: _pageNumber,
        hasNextPage: _hasNextPage,
      ),
    );
  }

  void _toggle() {
    if (!widget.enabled) return;
    if (_open) {
      _removeOverlay();
      setState(() {});
      return;
    }
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      _fieldWidth = box.size.width;
    }
    _syncFromWidget();
    _replaceScrollController();
    _open = true;
    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => QuotationLookupDropdownOverlay(
        fieldKey: _fieldKey,
        fieldWidth: _fieldWidth,
        menuMaxHeight: widget.menuMaxHeight,
        useTallestSide: widget.useTallestSide,
        items: _visibleItems(),
        search: _searchField(),
        selectedId: widget.selectedId,
        loadingMore: _loadingMore,
        scrollController: _scrollController,
        onSelect: _select,
        onNearEnd: _onNearEnd,
        createLabel: widget.createLabel,
        onCreate: widget.onCreate == null ? null : _create,
        onDismiss: () {
          _removeOverlay();
          setState(() {});
        },
      ),
    );
    Overlay.of(context, rootOverlay: widget.rootOverlay).insert(_overlayEntry!);
    setState(() {});
    _loadMoreIfStillAtEnd();
  }

  void _replaceScrollController() {
    _scrollController.removeListener(_onScrollOffset);
    _scrollController.dispose();
    _scrollController = ScrollController()..addListener(_onScrollOffset);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _open = false;
    _query = '';
    _searchCtrl.clear();
  }

  void _onSearch(String value) {
    _query = value;
    _overlayEntry?.markNeedsBuild();
    _loadMoreIfStillAtEnd();
  }

  Widget? _searchField() {
    if (!widget.searchable) return null;
    return QuotationLookupSearchField(
      controller: _searchCtrl,
      hint: widget.searchHint,
      onChanged: _onSearch,
    );
  }

  List<QuotationLookupOption> _visibleItems() {
    if (!widget.searchable) return _items;
    return _matchingOptions(_items, _query);
  }

  void _create() {
    _removeOverlay();
    if (!mounted) return;
    setState(() {});
    widget.onCreate?.call();
  }

  void _select(QuotationLookupOption item) {
    widget.onSelected(
      QuotationLookupDropdownResult(
        selected: item,
        items: List<QuotationLookupOption>.from(_items),
        pageNumber: _pageNumber,
        hasNextPage: _hasNextPage,
      ),
    );
    _removeOverlay();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = _fieldLabel(
      valueLabel: widget.valueLabel,
      selectedId: widget.selectedId,
      items: widget.items,
    );
    final hasValue = shown != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(widget.label),
        InkWell(
          key: _fieldKey,
          onTap: widget.enabled ? _toggle : null,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: salesFieldDecoration(context).copyWith(
              suffixIcon: Icon(
                _open
                    ? Icons.arrow_drop_up_rounded
                    : Icons.arrow_drop_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: Text(
              hasValue ? shown : widget.hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

List<QuotationLookupOption> _matchingOptions(
  List<QuotationLookupOption> items,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return items;
  return [
    for (final item in items)
      if (item.name.toLowerCase().contains(text)) item,
  ];
}

String? _fieldLabel({
  required String? valueLabel,
  required String? selectedId,
  required List<QuotationLookupOption> items,
}) {
  final label = valueLabel?.trim() ?? '';
  if (label.isNotEmpty) return label;
  final id = selectedId?.trim() ?? '';
  if (id.isEmpty) return null;
  for (final item in items) {
    if (item.id != id) continue;
    final name = item.name.trim();
    if (name.isNotEmpty) return name;
  }
  return null;
}
