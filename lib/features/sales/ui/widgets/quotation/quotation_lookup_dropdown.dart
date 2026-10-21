import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_lookup_dropdown_menu.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_lookup_search_field.dart';

class QuotationLookupDropdownResult {
  const QuotationLookupDropdownResult({
    required this.selected,
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final QuotationLookupOption selected;
  final List<QuotationLookupOption> items;
  final int pageNumber;
  final bool hasNextPage;
}

typedef QuotationLookupPageLoader =
    Future<QuotationLookupPage> Function(int nextPage);

class QuotationLookupDropdown extends StatefulWidget {
  const QuotationLookupDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
    required this.loadPage,
    required this.onSelected,
    this.onPageLoaded,
    this.selectedId,
    this.valueLabel,
    this.enabled = true,
    this.menuMaxHeight = 240,
    this.useTallestSide = false,
    this.rootOverlay = false,
    this.searchable = false,
    this.searchHint = '',
    this.createLabel,
    this.onCreate,
  });

  final String label;
  final String hint;
  final List<QuotationLookupOption> items;
  final int pageNumber;
  final bool hasNextPage;
  final QuotationLookupPageLoader loadPage;
  final ValueChanged<QuotationLookupDropdownResult> onSelected;
  final ValueChanged<QuotationLookupDropdownResult>? onPageLoaded;
  final String? selectedId;
  final String? valueLabel;
  final bool enabled;
  final double menuMaxHeight;
  final bool useTallestSide;
  final bool rootOverlay;
  final bool searchable;
  final String searchHint;
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  State<QuotationLookupDropdown> createState() =>
      _QuotationLookupDropdownState();
}

class _QuotationLookupDropdownState extends State<QuotationLookupDropdown> {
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
    _overlayEntry = OverlayEntry(builder: _buildOverlay);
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

  Widget _buildOverlay(BuildContext overlayContext) {
    final keyboard = MediaQuery.viewInsetsOf(overlayContext).bottom;
    final rect = _fieldRect(overlayContext);
    final overlayHeight = _overlayHeight(overlayContext);
    final openAbove = _openAbove(rect, overlayHeight);
    final spot = _menuSpot(
      rect: rect,
      overlayHeight: overlayHeight,
      openAbove: openAbove,
      keyboard: keyboard,
      cap: widget.menuMaxHeight,
    );
    final left = rect?.left ?? 0;
    final width = rect?.width ?? _fieldWidth;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _removeOverlay();
              setState(() {});
            },
          ),
        ),
        Positioned(
          left: left,
          top: spot.top,
          bottom: spot.bottom,
          width: width,
          child: QuotationLookupDropdownMenu(
            items: _visibleItems(),
            search: _searchField(),
            selectedId: widget.selectedId,
            loadingMore: _loadingMore,
            scrollController: _scrollController,
            onSelect: _select,
            onNearEnd: _onNearEnd,
            maxHeight: spot.height,
            createLabel: widget.onCreate == null ? null : widget.createLabel,
            onCreate: widget.onCreate == null ? null : _create,
          ),
        ),
      ],
    );
  }

  Rect? _fieldRect(BuildContext overlayContext) {
    final fieldBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
    if (fieldBox == null || !fieldBox.hasSize || overlayBox == null) {
      return null;
    }
    final fieldOrigin = fieldBox.localToGlobal(Offset.zero);
    final overlayOrigin = overlayBox.localToGlobal(Offset.zero);
    return (fieldOrigin - overlayOrigin) & fieldBox.size;
  }

  double _overlayHeight(BuildContext overlayContext) {
    final overlayBox =
        Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
    return overlayBox?.size.height ?? widget.menuMaxHeight;
  }

  bool _openAbove(Rect? rect, double overlayHeight) {
    if (!widget.useTallestSide || rect == null) return false;
    final below = overlayHeight - rect.bottom - 16;
    final above = rect.top - 16;
    return above > below;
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

({double? top, double? bottom, double height}) _menuSpot({
  required Rect? rect,
  required double overlayHeight,
  required bool openAbove,
  required double keyboard,
  required double cap,
}) {
  final fieldBottom = (rect?.bottom ?? 0) + 4;
  final fieldTop = rect?.top ?? 0;
  if (openAbove) {
    return (
      top: null,
      bottom: overlayHeight - fieldTop + 4,
      height: _fitHeight(fieldTop - 16, cap),
    );
  }
  final visibleBottom = overlayHeight - keyboard;
  final below = visibleBottom - fieldBottom - 8;
  if (keyboard <= 0 || below >= 48) {
    return (top: fieldBottom, bottom: null, height: _fitHeight(below, cap));
  }
  return (
    top: null,
    bottom: keyboard + 8,
    height: _fitHeight(visibleBottom - 16, cap),
  );
}

double _fitHeight(double space, double cap) {
  if (space < 48) return 48;
  if (space > cap) return cap;
  return space;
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
